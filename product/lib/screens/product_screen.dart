import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductGridScreen extends StatefulWidget {
  const ProductGridScreen({super.key});

  @override
  State<ProductGridScreen> createState() => _ProductGridScreenState();
}

class _ProductGridScreenState extends State<ProductGridScreen> {
  // Daftar semua produk yang diambil dari API
  List<Product> products = [];

  // Daftar produk yang sudah difilter
  List<Product> filteredProducts = [];

  // Daftar kategori produk yang tersedia
  List<String> categories = [];

  // Variabel untuk menyimpan pilihan filter dan pencarian
  String? selectedCategory;
  String? selectedSort;
  String searchQuery = '';

  // Controller untuk kolom pencarian
  final TextEditingController _searchController = TextEditingController();

  // Indikator loading dan error
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  // Ambil data produk dari API menggunakan service
  Future<void> fetchProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      products = await ProductService.fetchProducts();
      filteredProducts = products;

      // Ambil daftar kategori unik
      categories = products.map((p) => p.category).toSet().toList();

      setState(() => isLoading = false);
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Terjadi kesalahan: $e';
      });
    }
  }

  // Fungsi untuk memfilter dan mengurutkan produk
  void _filterProducts() {
    setState(() {
      filteredProducts = products.where((product) {
        final title = product.title.toLowerCase();
        final query = searchQuery.toLowerCase();

        final matchesSearch = title.contains(query);
        final matchesCategory =
            selectedCategory == null || product.category == selectedCategory;

        return matchesSearch && matchesCategory;
      }).toList();

      // Urutkan sesuai pilihan
      if (selectedSort == 'Harga Tertinggi') {
        filteredProducts.sort((a, b) => b.price.compareTo(a.price));
      } else if (selectedSort == 'Harga Terendah') {
        filteredProducts.sort((a, b) => a.price.compareTo(b.price));
      } else if (selectedSort == 'Rating Tertinggi') {
        filteredProducts.sort((a, b) => b.rating.compareTo(a.rating));
      } else if (selectedSort == 'Rating Terendah') {
        filteredProducts.sort((a, b) => a.rating.compareTo(b.rating));
      }
    });
  }

  // Fungsi reset filter & pencarian
  void _resetFilter() {
    setState(() {
      searchQuery = '';
      selectedCategory = null;
      selectedSort = null;
      _searchController.clear();
      filteredProducts = products;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('Produk Online')),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(child: Text(errorMessage!))
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Cari produk berdasarkan nama...',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => searchQuery = value);
                      _filterProducts();
                    },
                  ),
                ),
                const SizedBox(width: 6),
                if (searchQuery.isNotEmpty ||
                    selectedCategory != null ||
                    selectedSort != null)
                  IconButton(
                    icon: const Icon(Icons.refresh,
                        color: Colors.black87),
                    tooltip: 'Reset filter & pencarian',
                    onPressed: _resetFilter,
                    splashRadius: 22,
                  ),
              ],
            ),
          ),

          // Dropdown filter kategori dan urutan
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                // Filter kategori
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: 'Kategori',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('Semua Kategori'),
                      ),
                      ...categories.map(
                            (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => selectedCategory = value);
                      _filterProducts();
                    },
                  ),
                ),
                const SizedBox(width: 10),

                // Urutkan berdasarkan harga atau rating
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedSort,
                    decoration: InputDecoration(
                      labelText: 'Urutkan',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: null, child: Text('Default')),
                      DropdownMenuItem(
                          value: 'Harga Tertinggi',
                          child: Text('Harga Tertinggi')),
                      DropdownMenuItem(
                          value: 'Harga Terendah',
                          child: Text('Harga Terendah')),
                      DropdownMenuItem(
                          value: 'Rating Tertinggi',
                          child: Text('Rating Tertinggi')),
                      DropdownMenuItem(
                          value: 'Rating Terendah',
                          child: Text('Rating Terendah')),
                    ],
                    onChanged: (value) {
                      setState(() => selectedSort = value);
                      _filterProducts();
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Grid produk
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.65,
              ),
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                final product = filteredProducts[index];
                return GestureDetector(
                  onTap: () => _showProductDetail(context, product),
                  child: Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    shadowColor: primaryColor.withOpacity(0.3),
                    elevation: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Gambar
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(15)),
                          child: Image.network(
                            product.image,
                            height: 130,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),

                        // Info produk
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                product.category,
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '\$${product.price}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.star,
                                      color: Colors.amber, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    product.rating.toString(),
                                    style:
                                    const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Menampilkan detail produk
  void _showProductDetail(BuildContext context, Product product) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(product.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.network(product.image, height: 150),
              const SizedBox(height: 10),
              Text(product.description),
              const SizedBox(height: 10),
              Text('Harga: \$${product.price}'),
              Text('Kategori: ${product.category}'),
              Text('Rating: ${product.rating}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.primary,
            ),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}