import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:google_fonts/google_fonts.dart';
import '../services/navigation_service.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';
import '../providers/address_provider.dart';
import '../providers/payment_method_provider.dart';
import '../models/address.dart';
import '../models/payment_method.dart';
import '../utils/app_colors.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  int _currentStep = 0;
  String _selectedShippingMethod = 'Standard Shipping';
  String _selectedPaymentMethod = 'Credit Card';
  
  // Selected addresses and payment methods
  Address? _selectedShippingAddress;
  Address? _selectedBillingAddress;
  PaymentMethod? _selectedPaymentMethodObj;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  // Form keys for validation
  final _shippingFormKey = GlobalKey<FormState>();
  final _paymentFormKey = GlobalKey<FormState>();

  // Validation state
  Map<String, String?> _validationErrors = {};

  final List<String> _shippingMethods = [
    'Standard Shipping',
    'Express Shipping',
  ];

  final List<String> _paymentMethods = [
    'Credit Card',
    'PayPal',
    'Apple Pay',
    'Google Pay',
  ];

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    // Start animations
    _fadeController.forward();
    _slideController.forward();

    // Pre-fill with user data if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      if (authProvider.isAuthenticated && authProvider.user != null) {
        _emailController.text = authProvider.user!.email;
        _firstNameController.text = authProvider.user!.firstName;
        _lastNameController.text = authProvider.user!.lastName;
        
        // Pre-fill with user addresses and payment methods
        final addressProvider = context.read<AddressProvider>();
        final paymentMethodProvider = context.read<PaymentMethodProvider>();
        
        if (addressProvider.hasAddresses) {
          _selectedShippingAddress = addressProvider.defaultAddress;
          _selectedBillingAddress = addressProvider.defaultAddress;
        }
        
        if (paymentMethodProvider.hasPaymentMethods) {
          _selectedPaymentMethodObj = paymentMethodProvider.defaultPaymentMethod;
          _selectedPaymentMethod = _selectedPaymentMethodObj?.type ?? 'Credit Card';
        }
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipCodeController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          if (cartProvider.items.isEmpty) {
            return _buildEmptyCart();
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 100,
                floating: false,
                pinned: true,
                backgroundColor: AppColors.background,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadowLight,
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: _buildAppBar(),
                  ),
                ),
              ),

              // Checkout Steps
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: _buildCheckoutSteps(),
                  ),
                ),
              ),

              // Step Content
              SliverToBoxAdapter(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildStepContent(cartProvider),
                ),
              ),

              // Bottom Spacing
              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
          );
        },
      ),

      // Bottom Action Bar
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          if (cartProvider.items.isEmpty) return const SizedBox.shrink();

          return _buildBottomActionBar(cartProvider);
        },
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          // Back Button
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.gray100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon:
                  const Icon(Icons.arrow_back, color: AppColors.textSecondary),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const SizedBox(width: 16),

          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Checkout',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Complete your purchase',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutSteps() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Row(
        children: [
          _buildStep(0, 'Shipping', Icons.local_shipping),
          _buildStepConnector(),
          _buildStep(1, 'Payment', Icons.payment),
          _buildStepConnector(),
          _buildStep(2, 'Review', Icons.receipt),
        ],
      ),
    );
  }

  Widget _buildStep(int stepIndex, String title, IconData icon) {
    final isActive = _currentStep == stepIndex;
    final isCompleted = _currentStep > stepIndex;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isCompleted
                  ? AppColors.success
                  : isActive
                      ? AppColors.primary
                      : AppColors.gray200,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCompleted ? Icons.check : icon,
              color:
                  isCompleted || isActive ? AppColors.white : AppColors.gray400,
              size: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isActive ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepConnector() {
    return Container(
      height: 2,
      width: 20,
      color: _currentStep > 0 ? AppColors.success : AppColors.gray200,
    );
  }

  Widget _buildStepContent(CartProvider cartProvider) {
    switch (_currentStep) {
      case 0:
        return _buildShippingStep();
      case 1:
        return _buildPaymentStep();
      case 2:
        return _buildReviewStep(cartProvider);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildNoAddressesMessage() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 48,
            color: AppColors.warning,
          ),
          const SizedBox(height: 16),
          Text(
            'No addresses found',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please add an address to continue with checkout',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/addresses');
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Address'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressSelectionCard(
    Address address,
    bool isSelected,
    Function(Address) onSelect, {
    bool isBilling = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => onSelect(address),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Radio<Address>(
                value: address,
                groupValue: isBilling ? _selectedBillingAddress : _selectedShippingAddress,
                onChanged: (value) {
                  if (value != null) onSelect(value);
                },
                activeColor: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          address.type == 'Home' ? Icons.home : Icons.business,
                          color: AppColors.primary,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          address.type,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (address.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Default',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      address.name,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      address.address1,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (address.address2 != null && address.address2!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        address.address2!,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '${address.city}, ${address.state} ${address.zipCode}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      address.country,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      address.phone,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShippingStep() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Form(
        key: _shippingFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Shipping Information',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),

            // Contact Information
            _buildSectionTitle('Contact Information *'),
            const SizedBox(height: 12),
            _buildValidatedTextField(
              _emailController, 
              'Email Address *', 
              Icons.email,
              validator: _validateEmail,
            ),
            const SizedBox(height: 12),
            _buildValidatedTextField(
              _phoneController, 
              'Phone Number *', 
              Icons.phone,
              validator: _validatePhone,
            ),

            const SizedBox(height: 24),

            // Shipping Address Selection
            _buildSectionTitle('Shipping Address *'),
            const SizedBox(height: 12),
            Consumer<AddressProvider>(
              builder: (context, addressProvider, child) {
                if (addressProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!addressProvider.hasAddresses) {
                  return _buildNoAddressesMessage();
                }

                return Column(
                  children: [
                    ...addressProvider.addresses.map((address) => _buildAddressSelectionCard(
                      address,
                      _selectedShippingAddress?.id == address.id,
                      (selectedAddress) {
                        setState(() {
                          _selectedShippingAddress = selectedAddress;
                        });
                      },
                    )),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/addresses');
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add New Address'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 24),

            // Billing Address (same as shipping by default)
            _buildSectionTitle('Billing Address'),
            const SizedBox(height: 12),
            CheckboxListTile(
              title: Text(
                'Use same address for billing',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              value: _selectedBillingAddress == _selectedShippingAddress,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _selectedBillingAddress = _selectedShippingAddress;
                  } else {
                    _selectedBillingAddress = null;
                  }
                });
              },
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            if (_selectedBillingAddress != _selectedShippingAddress) ...[
              const SizedBox(height: 12),
              Consumer<AddressProvider>(
                builder: (context, addressProvider, child) {
                  if (addressProvider.hasAddresses) {
                    return Column(
                      children: [
                        ...addressProvider.addresses.map((address) => _buildAddressSelectionCard(
                          address,
                          _selectedBillingAddress?.id == address.id,
                          (selectedAddress) {
                            setState(() {
                              _selectedBillingAddress = selectedAddress;
                            });
                          },
                          isBilling: true,
                        )),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],

            const SizedBox(height: 24),

            // Shipping Method
            _buildSectionTitle('Shipping Method *'),
            const SizedBox(height: 12),
            ..._shippingMethods.map((method) => _buildShippingMethodCard(method)),
            const SizedBox(height: 8),
            if (_selectedShippingMethod.isEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: AppColors.error, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Please select a shipping method to continue',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoPaymentMethodsMessage() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.credit_card_outlined,
            size: 48,
            color: AppColors.warning,
          ),
          const SizedBox(height: 16),
          Text(
            'No payment methods found',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please add a payment method to continue with checkout',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/payment-methods');
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Payment Method'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSelectionCard(
    PaymentMethod paymentMethod,
    bool isSelected,
    Function(PaymentMethod) onSelect,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => onSelect(paymentMethod),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Radio<PaymentMethod>(
                value: paymentMethod,
                groupValue: _selectedPaymentMethodObj,
                onChanged: (value) {
                  if (value != null) onSelect(value);
                },
                activeColor: AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _getPaymentIcon(paymentMethod.type),
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          paymentMethod.displayName,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (paymentMethod.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Default',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Cardholder: ${paymentMethod.cardholderName}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Expires: ${paymentMethod.expiryDate}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentStep() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Form(
        key: _paymentFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment Information',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),

            // Payment Method Selection
            _buildSectionTitle('Payment Method *'),
            const SizedBox(height: 12),
            Consumer<PaymentMethodProvider>(
              builder: (context, paymentMethodProvider, child) {
                if (paymentMethodProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!paymentMethodProvider.hasPaymentMethods) {
                  return _buildNoPaymentMethodsMessage();
                }

                return Column(
                  children: [
                    ...paymentMethodProvider.paymentMethods.map((method) => _buildPaymentMethodSelectionCard(
                      method,
                      _selectedPaymentMethodObj?.id == method.id,
                      (selectedMethod) {
                        setState(() {
                          _selectedPaymentMethodObj = selectedMethod;
                          _selectedPaymentMethod = selectedMethod.type;
                        });
                      },
                    )),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/payment-methods');
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add New Payment Method'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewStep(CartProvider cartProvider) {
    final subtotal = cartProvider.totalAmount;
    final shipping =
        _selectedShippingMethod == 'Express Shipping' ? 15.0 : 10.0;
    final tax = subtotal * 0.08;
    final total = subtotal + shipping + tax;

    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Review',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),

          // Order Items
          _buildSectionTitle('Order Items'),
          const SizedBox(height: 12),
          ...cartProvider.items.values.map((item) => _buildOrderItemCard(item)),

          const SizedBox(height: 24),

          // Shipping Information
          _buildSectionTitle('Shipping Information'),
          const SizedBox(height: 12),
          if (_selectedShippingAddress != null)
            _buildInfoCard(
              Icons.location_on,
              _selectedShippingAddress!.name,
              _selectedShippingAddress!.fullAddress,
            )
          else
            _buildInfoCard(
              Icons.person,
              '${_firstNameController.text} ${_lastNameController.text}',
              '${_addressController.text}, ${_cityController.text} ${_zipCodeController.text}',
            ),

          const SizedBox(height: 24),

          // Billing Information
          _buildSectionTitle('Billing Information'),
          const SizedBox(height: 12),
          if (_selectedBillingAddress != null)
            _buildInfoCard(
              Icons.receipt,
              _selectedBillingAddress!.name,
              _selectedBillingAddress!.fullAddress,
            )
          else
            _buildInfoCard(
              Icons.receipt,
              'Same as shipping',
              'Billing address will be the same as shipping address',
            ),

          const SizedBox(height: 24),

          // Payment Information
          _buildSectionTitle('Payment Method'),
          const SizedBox(height: 12),
          if (_selectedPaymentMethodObj != null)
            _buildInfoCard(
              Icons.payment,
              _selectedPaymentMethodObj!.displayName,
              'Cardholder: ${_selectedPaymentMethodObj!.cardholderName}',
            )
          else
            _buildInfoCard(
              Icons.payment,
              _selectedPaymentMethod,
              'Payment will be processed securely',
            ),

          const SizedBox(height: 24),

          // Order Summary
          _buildSectionTitle('Order Summary'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSummaryRow(
                    'Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
                _buildSummaryRow(
                    'Shipping', '\$${shipping.toStringAsFixed(2)}'),
                _buildSummaryRow('Tax', '\$${tax.toStringAsFixed(2)}'),
                const Divider(height: 24),
                _buildSummaryRow('Total', '\$${total.toStringAsFixed(2)}',
                    isTotal: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.gray200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.gray200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildValidatedTextField(
    TextEditingController controller, 
    String label, 
    IconData icon,
    {String? Function(String?)? validator}
  ) {
    return TextFormField(
      controller: controller,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.gray200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.gray200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
      ),
    );
  }

  // Validation methods
  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    // Remove spaces, dashes, parentheses for validation
    String cleanPhone = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    // Allow 10-15 digits, optionally starting with + or country code
    if (!RegExp(r'^[\+]?[\d]{10,15}$').hasMatch(cleanPhone)) {
      return 'Please enter a valid phone number (10-15 digits)';
    }
    return null;
  }

  String? _validateZipCode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'ZIP code is required';
    }
    if (!RegExp(r'^\d{5}(-\d{4})?$').hasMatch(value)) {
      return 'Please enter a valid ZIP code';
    }
    return null;
  }

  String? _validateCardNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Card number is required';
    }
    String cleanedValue = value.replaceAll(RegExp(r'\s'), '');
    if (!RegExp(r'^\d{13,19}$').hasMatch(cleanedValue)) {
      return 'Please enter a valid card number';
    }
    return null;
  }

  String? _validateExpiry(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Expiry date is required';
    }
    if (!RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$').hasMatch(value)) {
      return 'Please enter valid expiry (MM/YY)';
    }
    return null;
  }

  String? _validateCVV(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'CVV is required';
    }
    if (!RegExp(r'^\d{3,4}$').hasMatch(value)) {
      return 'Please enter a valid CVV';
    }
    return null;
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0: // Shipping step
        final shippingState = _shippingFormKey.currentState;
        bool formValid = shippingState != null && shippingState.validate();
        bool shippingMethodSelected = _selectedShippingMethod.isNotEmpty;
        bool addressSelected = _selectedShippingAddress != null;
        
        // Debug logging
        print('DEBUG: Form state: ${shippingState != null}');
        print('DEBUG: Form valid: $formValid');
        print('DEBUG: Shipping method selected: $_selectedShippingMethod');
        print('DEBUG: Shipping method selected (bool): $shippingMethodSelected');
        print('DEBUG: Address selected: $addressSelected');
        
        // Debug individual field values
        print('DEBUG: Email: "${_emailController.text}"');
        print('DEBUG: Phone: "${_phoneController.text}"');
        
        if (formValid && shippingMethodSelected && addressSelected) {
          return true;
        } else {
          String errorMessage = 'Please fill in all required shipping information';
          if (formValid && !shippingMethodSelected) {
            errorMessage = 'Please select a shipping method';
          } else if (formValid && !addressSelected) {
            errorMessage = 'Please select a shipping address';
          } else if (!formValid && (shippingMethodSelected && addressSelected)) {
            errorMessage = 'Please check your form fields for errors';
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: AppColors.error,
            ),
          );
          return false;
        }
      case 1: // Payment step
        bool paymentMethodSelected = _selectedPaymentMethodObj != null;
        
        if (paymentMethodSelected) {
          return true;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please select a payment method'),
              backgroundColor: AppColors.error,
            ),
          );
          return false;
        }
      case 2: // Review step
        // All validation should be done in previous steps
        return true;
      default:
        return true;
    }
  }

  Widget _buildShippingMethodCard(String method) {
    final isSelected = _selectedShippingMethod == method;
    final price = method == 'Express Shipping' ? '\$15.00' : '\$10.00';
    final duration = method == 'Express Shipping'
        ? '1-2 business days'
        : '3-5 business days';

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedShippingMethod = method;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:
              isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.gray200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : AppColors.gray200,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: AppColors.white, size: 14)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    duration,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              price,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodCard(String method) {
    final isSelected = _selectedPaymentMethod == method;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = method;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color:
              isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.gray200,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : AppColors.gray200,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: AppColors.white, size: 14)
                  : null,
            ),
            const SizedBox(width: 12),
            Icon(
              _getPaymentIcon(method),
              color: AppColors.textSecondary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              method,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'Credit Card':
        return Icons.credit_card;
      case 'PayPal':
        return Icons.payment;
      case 'Apple Pay':
        return Icons.apple;
      case 'Google Pay':
        return Icons.android;
      default:
        return Icons.payment;
    }
  }

  Widget _buildOrderItemCard(dynamic item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.gray200),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 60,
              height: 60,
              child: item.product.images.isNotEmpty
                  ? Image.network(
                      item.product.images.first,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: AppColors.gray100,
                          child:
                              const Icon(Icons.image, color: AppColors.gray400),
                        );
                      },
                    )
                  : Container(
                      color: AppColors.gray100,
                      child: const Icon(Icons.image, color: AppColors.gray400),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Qty: ${item.quantity}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                // Display selected size and color
                if (item.selectedOptions != null &&
                    (item.selectedOptions!['size'] != null ||
                        item.selectedOptions!['color'] != null))
                  const SizedBox(height: 2),
                if (item.selectedOptions != null &&
                    (item.selectedOptions!['size'] != null ||
                        item.selectedOptions!['color'] != null))
                  Text(
                    _formatSelectedOptions(item.selectedOptions!),
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            '\$${(item.product.price * item.quantity).toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gray200),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: isTotal ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(CartProvider cartProvider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        minimum: const EdgeInsets.only(bottom: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.15, // Max 15% of screen height
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: ElevatedButton(
              onPressed: () {
                if (_currentStep < 2) {
                  if (_validateCurrentStep()) {
                    setState(() {
                      _currentStep++;
                    });
                  }
                } else {
                  if (_validateCurrentStep()) {
                    _processOrder(cartProvider);
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _currentStep == 2 ? 'Place Order' : 'Continue',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _processOrder(CartProvider cartProvider) async {
    // Debug the final validation
    bool shippingFormValid = _shippingFormKey.currentState != null && _shippingFormKey.currentState!.validate();
    bool shippingMethodSelected = _selectedShippingMethod.isNotEmpty;
    
    print('DEBUG FINAL: Shipping form valid: $shippingFormValid');
    print('DEBUG FINAL: Shipping method selected: $shippingMethodSelected');
    print('DEBUG FINAL: Selected method: $_selectedShippingMethod');
    print('DEBUG FINAL: Current step: $_currentStep');
    
    // Skip the redundant validation since we already validated in _validateCurrentStep
    // Just proceed with order processing
    print('DEBUG: Proceeding with order processing...');

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Processing your order...'),
          ],
        ),
      ),
    );

    try {
      // Prepare order data
      final orderData = {
        'email': _emailController.text,
        'shipping_address': _selectedShippingAddress != null ? {
          'first_name': _selectedShippingAddress!.name.split(' ').first,
          'last_name': _selectedShippingAddress!.name.split(' ').length > 1 
              ? _selectedShippingAddress!.name.split(' ').skip(1).join(' ') 
              : '',
          'address_1': _selectedShippingAddress!.address1,
          'address_2': _selectedShippingAddress!.address2,
          'city': _selectedShippingAddress!.city,
          'state': _selectedShippingAddress!.state,
          'postal_code': _selectedShippingAddress!.zipCode,
          'country_code': _selectedShippingAddress!.country.toLowerCase(),
          'phone': _selectedShippingAddress!.phone,
        } : {
          'first_name': _firstNameController.text,
          'last_name': _lastNameController.text,
          'address_1': _addressController.text,
          'city': _cityController.text,
          'postal_code': _zipCodeController.text,
          'country_code': 'us', // Default to US
        },
        'billing_address': _selectedBillingAddress != null ? {
          'first_name': _selectedBillingAddress!.name.split(' ').first,
          'last_name': _selectedBillingAddress!.name.split(' ').length > 1 
              ? _selectedBillingAddress!.name.split(' ').skip(1).join(' ') 
              : '',
          'address_1': _selectedBillingAddress!.address1,
          'address_2': _selectedBillingAddress!.address2,
          'city': _selectedBillingAddress!.city,
          'state': _selectedBillingAddress!.state,
          'postal_code': _selectedBillingAddress!.zipCode,
          'country_code': _selectedBillingAddress!.country.toLowerCase(),
          'phone': _selectedBillingAddress!.phone,
        } : {
          'first_name': _selectedShippingAddress?.name.split(' ').first ?? _firstNameController.text,
          'last_name': _selectedShippingAddress?.name.split(' ').length == 1 
              ? '' 
              : _selectedShippingAddress?.name.split(' ').skip(1).join(' ') ?? _lastNameController.text,
          'address_1': _selectedShippingAddress?.address1 ?? _addressController.text,
          'city': _selectedShippingAddress?.city ?? _cityController.text,
          'postal_code': _selectedShippingAddress?.zipCode ?? _zipCodeController.text,
          'country_code': _selectedShippingAddress?.country.toLowerCase() ?? 'us',
        },
        'shipping_methods': [
          {
            'option_id': _selectedShippingMethod == 'Express Shipping'
                ? 'express'
                : 'standard',
          }
        ],
        'payment_method': _selectedPaymentMethodObj != null ? {
          'provider_id': _selectedPaymentMethodObj!.type.toLowerCase().replaceAll(' ', '_'),
          'data': {
            'card_type': _selectedPaymentMethodObj!.cardType,
            'last_four': _selectedPaymentMethodObj!.lastFour,
            'expiry_month': _selectedPaymentMethodObj!.expiryMonth,
            'expiry_year': _selectedPaymentMethodObj!.expiryYear,
            'cardholder_name': _selectedPaymentMethodObj!.cardholderName,
          },
        } : {
          'provider_id':
              _selectedPaymentMethod.toLowerCase().replaceAll(' ', '_'),
        },
        'items': cartProvider.items.values
            .map((item) => {
                  'variant_id': item.product.id,
                  'quantity': item.quantity,
                  'title': item.product.title,
                  'unit_price': item.product.price,
                  'thumbnail': item.product.images.isNotEmpty ? item.product.images.first : null,
                  'color': item.selectedOptions?['color'],
                  'size': item.selectedOptions?['size'],
                })
            .toList(),
      };

      // Create order using Medusa API
      final orderProvider = context.read<OrderProvider>();
      final createdOrder = await orderProvider.createOrder(orderData);

      // Close loading dialog
      Navigator.of(context).pop();

      if (createdOrder != null) {
        // Clear cart after successful order
        cartProvider.clearCart();

        // Show success dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: AppColors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Order Placed!',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(
              'Your order has been successfully placed. Order ID: ${createdOrder.id}',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  AppNavigation.navigate('/orders');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'View Orders',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      } else {
        // Show error dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Order Failed'),
            content: const Text('Failed to place order. Please try again.'),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      Navigator.of(context).pop();

      // Show error dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: Text('Failed to place order: $e'),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildEmptyCart() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Checkout',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  color: AppColors.gray100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  size: 60,
                  color: AppColors.gray400,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Your cart is empty',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add some products to your cart to checkout',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => NavigationService.goToProducts(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Start Shopping',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to format selected options (size and color)
  String _formatSelectedOptions(Map<String, dynamic> options) {
    List<String> formattedOptions = [];

    if (options['size'] != null) {
      formattedOptions.add('Size: ${options['size']}');
    }

    if (options['color'] != null) {
      formattedOptions.add('Color: ${options['color']}');
    }

    return formattedOptions.join(' • ');
  }
}
