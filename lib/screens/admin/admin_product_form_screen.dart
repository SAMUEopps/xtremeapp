// lib/screens/admin/admin_product_form_screen.dart
import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../services/auth_service.dart';
import '../../models/product.dart';

class AdminProductFormScreen extends StatefulWidget {
  final Product? product;
  
  const AdminProductFormScreen({super.key, this.product});

  @override
  State<AdminProductFormScreen> createState() => _AdminProductFormScreenState();
}

class _AdminProductFormScreenState extends State<AdminProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _priceController = TextEditingController();
  final _comparePriceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _shortDescriptionController = TextEditingController();
  final _brandController = TextEditingController();
  final _genderController = TextEditingController();
  final _categoryController = TextEditingController();
  
  bool _isActive = true;
  bool _isFeatured = false;
  bool _isLoading = false;
  List<String> _tags = [];
  final TextEditingController _tagController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _populateForm();
    }
  }

  void _populateForm() {
    _nameController.text = widget.product!.name;
    _skuController.text = widget.product!.sku;
    _priceController.text = widget.product!.price.toString();
    _comparePriceController.text = widget.product!.comparePrice?.toString() ?? '';
    _stockController.text = widget.product!.stock.toString();
    _descriptionController.text = widget.product!.description ?? '';
    _shortDescriptionController.text = widget.product!.shortDescription ?? '';
    _brandController.text = widget.product!.brand ?? '';
    _genderController.text = widget.product!.gender;
    _categoryController.text = widget.product!.categoryName;
    _isActive = widget.product!.isActive;
    _isFeatured = widget.product!.isFeatured;
    _tags = List.from(widget.product!.tags);
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final productData = {
        'name': _nameController.text.trim(),
        'sku': _skuController.text.trim(),
        'price': double.parse(_priceController.text),
        'stock': int.parse(_stockController.text),
        'description': _descriptionController.text.trim(),
        'shortDescription': _shortDescriptionController.text.trim(),
        'brand': _brandController.text.trim(),
        'gender': _genderController.text.trim(),
        'category': _categoryController.text.trim(),
        'isActive': _isActive,
        'isFeatured': _isFeatured,
        'tags': _tags,
      };

      if (_comparePriceController.text.isNotEmpty) {
        productData['comparePrice'] = double.parse(_comparePriceController.text);
      }

      Product? result;
      if (widget.product != null) {
        result = await AdminService.updateProduct(
          widget.product!.id,
          productData,
          cookieHeader: authService.cookieHeader,
        );
      } else {
        result = await AdminService.createProduct(
          productData,
          cookieHeader: authService.cookieHeader,
        );
      }

      if (result != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.product != null ? 'Product updated!' : 'Product created!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _addTag() {
    if (_tagController.text.trim().isNotEmpty) {
      setState(() {
        _tags.add(_tagController.text.trim());
        _tagController.clear();
      });
    }
  }

  void _removeTag(int index) {
    setState(() {
      _tags.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.product != null ? 'Edit Product' : 'Add Product',
          style: const TextStyle(color: Color(0xFF15120b)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF15120b)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _saveProduct,
              child: const Text('Save', style: TextStyle(color: Color(0xFFfcbd04), fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFfcbd04)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTextField(_nameController, 'Product Name', Icons.production_quantity_limits, required: true),
                    const SizedBox(height: 16),
                    _buildTextField(_skuController, 'SKU', Icons.barcode_reader, required: true),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_priceController, 'Price', Icons.attach_money, keyboardType: TextInputType.number, required: true)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildTextField(_comparePriceController, 'Compare Price', Icons.money_off, keyboardType: TextInputType.number)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_stockController, 'Stock', Icons.inventory, keyboardType: TextInputType.number, required: true)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildTextField(_brandController, 'Brand', Icons.branding_watermark)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_categoryController, 'Category', Icons.category, required: true)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDropdownField(
                            'Gender',
                            _genderController.text.isEmpty ? 'unisex' : _genderController.text,
                            ['unisex', 'men', 'women', 'kids'],
                            (value) => _genderController.text = value!,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(_shortDescriptionController, 'Short Description', Icons.description, maxLines: 2),
                    const SizedBox(height: 16),
                    _buildTextField(_descriptionController, 'Full Description', Icons.article, maxLines: 5),
                    const SizedBox(height: 16),
                    
                    // Tags
                    const Text('Tags', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ..._tags.asMap().entries.map((entry) => Chip(
                          label: Text(entry.value),
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () => _removeTag(entry.key),
                        )),
                        Container(
                          width: 100,
                          child: TextField(
                            controller: _tagController,
                            decoration: InputDecoration(
                              hintText: 'Add tag...',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            onSubmitted: (_) => _addTag(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Status Switches
                    Row(
                      children: [
                        Expanded(
                          child: SwitchListTile(
                            title: const Text('Active'),
                            value: _isActive,
                            onChanged: (val) => setState(() => _isActive = val),
                            activeColor: const Color(0xFFfcbd04),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        Expanded(
                          child: SwitchListTile(
                            title: const Text('Featured'),
                            value: _isFeatured,
                            onChanged: (val) => setState(() => _isFeatured = val),
                            activeColor: const Color(0xFFfcbd04),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveProduct,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFfcbd04),
                          foregroundColor: const Color(0xFF15120b),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(widget.product != null ? 'Update Product' : 'Create Product'),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool required = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFfcbd04)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFfcbd04)),
        ),
      ),
      validator: required
          ? (value) => value == null || value.isEmpty ? '$label is required' : null
          : null,
    );
  }

  Widget _buildDropdownField(String label, String value, List<String> items, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
    );
  }
}