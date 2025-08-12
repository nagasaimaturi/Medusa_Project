# Frontend Button Documentation
## Medusa Commerce Flutter Application

This document provides a comprehensive overview of all buttons and their functionality across the frontend application.

---

## Table of Contents
1. [Button Types and Styling](#button-types-and-styling)
2. [Home Screen](#home-screen)
3. [Products Screen](#products-screen)
4. [Product Detail Screen](#product-detail-screen)
5. [Cart Screen](#cart-screen)
6. [Checkout Screen](#checkout-screen)
7. [Profile Screen](#profile-screen)
8. [Address Management](#address-management)
9. [Payment Methods](#payment-methods)
10. [Order History](#order-history)
11. [Search Screen](#search-screen)
12. [Settings Screen](#settings-screen)
13. [Help Screen](#help-screen)
14. [Pricing Screen](#pricing-screen)
15. [Solutions Screen](#solutions-screen)
16. [Developers Screen](#developers-screen)
17. [Widgets](#widgets)

---

## Button Types and Styling

### Global Button Themes
- **ElevatedButton**: Primary action buttons with solid background
- **OutlinedButton**: Secondary action buttons with outlined style
- **TextButton**: Minimal buttons for tertiary actions
- **IconButton**: Icon-only buttons for compact actions

### Button Styling
- **Border Radius**: 12px for most buttons, 8px for smaller ones
- **Padding**: Horizontal 24px, Vertical 16px (standard)
- **Colors**: Primary blue (#2563EB), White, Gray variants
- **Typography**: Google Fonts (Poppins/Inter), 16px, FontWeight.w600

---

## Home Screen

### Navigation Buttons
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Search Icon | IconButton | Opens search functionality | `/search` |
| Cart Icon | IconButton | Navigates to cart | `/cart` |
| Shop Now | ElevatedButton | Navigates to products | `/products` |
| Browse Products | ElevatedButton | Navigates to products | `/products` |

### Hero Section Buttons
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Get Started | ElevatedButton | Navigates to products | `/products` |
| View Demo | OutlinedButton | Demo functionality (placeholder) | None |

### CTA Section Buttons
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Browse Products | ElevatedButton | Navigates to products | `/products` |
| Sign Up | OutlinedButton | Navigates to profile | `/profile` |

---

## Products Screen

### Navigation Buttons
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Back Arrow (←) | IconButton | Returns to previous screen | `Navigator.pop()` |
| Cart Icon | IconButton | Navigates to cart | `CartScreen` |

### Filter and Sort Buttons
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Category Filter | TextButton | Filters by category | Updates product list |
| Price Range Toggle | IconButton | Shows/hides price filter | Toggles visibility |
| Sort Dropdown | DropdownButton | Changes sort order | Updates product list |
| Grid/List View | IconButton | Changes display mode | Toggles between grid/list |

### Product Action Buttons
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Add to Cart | ElevatedButton | Adds product to cart | Updates cart state |
| Wishlist Heart | IconButton | Toggles wishlist status | Updates wishlist |

---

## Product Detail Screen

### Navigation Buttons
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Back Arrow (←) | IconButton | Returns to previous screen | `Navigator.pop()` |
| Share Icon | IconButton | Shares product | Native share dialog |
| Wishlist Heart | IconButton | Toggles wishlist status | Updates wishlist |

### Product Selection Buttons
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Color Selection | RadioButton | Selects product color | Updates selected color |
| Size Selection | ElevatedButton | Selects product size | Updates selected size |
| Quantity +/- | IconButton | Adjusts quantity | Updates quantity value |

### Action Buttons
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Add to Cart | ElevatedButton | Adds product to cart | Shows success message + View Cart button |
| View Cart | ElevatedButton | Navigates to cart | `CartScreen` |
| Shop Similar | ElevatedButton | Navigates to products | `ProductsScreen` |

---

## Cart Screen

### Navigation Buttons
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Back Arrow (←) | IconButton | Returns to previous screen | `Navigator.pop()` |
| Continue Shopping | OutlinedButton | Navigates to products | `ProductsScreen` |

### Cart Item Buttons
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Quantity + | IconButton | Increases item quantity | Updates cart total |
| Quantity - | IconButton | Decreases item quantity | Updates cart total |
| Remove Item | IconButton | Removes item from cart | Updates cart state |
| Move to Wishlist | IconButton | Moves item to wishlist | Updates both cart and wishlist |

### Checkout Buttons
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Proceed to Checkout | ElevatedButton | Navigates to checkout | `CheckoutScreen` |

---

## Checkout Screen

### Navigation Buttons
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Back Arrow (←) | IconButton | Returns to previous screen | `Navigator.pop()` |
| Close Dialog | TextButton | Closes current dialog | `Navigator.pop()` |

### Step Navigation Buttons
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Next | ElevatedButton | Moves to next step | Validates current step |
| Previous | OutlinedButton | Returns to previous step | Preserves form data |
| Place Order | ElevatedButton | Submits order | Processes payment and creates order |

### Address and Payment Buttons
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Add New Address | OutlinedButton | Navigates to address form | `AddAddressScreen` |
| Add New Payment Method | OutlinedButton | Navigates to payment form | `AddPaymentMethodScreen` |

---

## Profile Screen

### Authentication Buttons
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Sign In | ElevatedButton | Opens sign-in dialog | Shows authentication form |
| Sign Up | OutlinedButton | Opens sign-up dialog | Shows registration form |
| Sign Out | OutlinedButton | Signs out user | Shows confirmation dialog |

### Profile Navigation Buttons
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Addresses | ListTile | Navigates to addresses | `/addresses` |
| Payment Methods | ListTile | Navigates to payment methods | `/payment-methods` |
| Settings | ListTile | Navigates to settings | `/settings` |
| Help & Support | ListTile | Navigates to help | `/help` |

---

## Address Management

### Addresses Screen
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Add New Address | ElevatedButton | Navigates to address form | `AddAddressScreen` |
| Edit Address | IconButton | Opens edit dialog | Shows edit form |
| Delete Address | IconButton | Opens delete dialog | Shows confirmation |
| Set as Default | IconButton | Sets default address | Updates address provider |

### Add/Edit Address Screen
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Save Address | ElevatedButton | Saves address | Validates and saves to provider |
| Cancel | TextButton | Returns to previous screen | `Navigator.pop()` |

---

## Payment Methods

### Payment Methods Screen
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Add New Payment Method | ElevatedButton | Navigates to payment form | `AddPaymentMethodScreen` |
| Edit Payment Method | IconButton | Opens edit dialog | Shows edit form |
| Delete Payment Method | IconButton | Opens delete dialog | Shows confirmation |
| Set as Default | IconButton | Sets default method | Updates payment provider |

### Add/Edit Payment Method Screen
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Save Payment Method | ElevatedButton | Saves payment method | Validates and saves to provider |
| Cancel | TextButton | Returns to previous screen | `Navigator.pop()` |

---

## Order History

### Order History Screen
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| View Product Details | ElevatedButton | Shows product modal | Displays product information |
| Download Invoice | ElevatedButton | Downloads order invoice | Triggers download |

### Product Details Modal
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Close | ElevatedButton | Closes modal | `Navigator.pop()` |
| Shop Similar | ElevatedButton | Navigates to products | `ProductsScreen` |

---

## Search Screen

### Search Functionality
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Search Icon | IconButton | Performs search | Executes search query |
| Clear Search | IconButton | Clears search input | Resets search results |

---

## Settings Screen

### Settings Actions
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Save Settings | ElevatedButton | Saves user preferences | Updates settings provider |
| Reset to Default | OutlinedButton | Resets to default values | Restores default settings |
| Close Dialog | TextButton | Closes settings dialog | `Navigator.pop()` |

---

## Help Screen

### Help Navigation
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Close Help | TextButton | Closes help dialog | `Navigator.pop()` |
| Contact Support | ElevatedButton | Opens support contact | Shows contact information |

---

## Pricing Screen

### Pricing Actions
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Back Arrow (←) | IconButton | Returns to previous screen | `NavigationService.goBack()` |
| Start Free Trial | ElevatedButton | Starts trial period | Triggers trial signup |
| Choose Plan | ElevatedButton | Selects pricing plan | Shows plan details |
| Get Started | ElevatedButton | Begins plan selection | Navigates to signup |

---

## Solutions Screen

### Solution Navigation
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Back Arrow (←) | IconButton | Returns to previous screen | `Navigator.pop()` |
| View Pricing Plans | ElevatedButton | Navigates to pricing | `/pricing` |

---

## Developers Screen

### Developer Resources
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Back Arrow (←) | IconButton | Returns to previous screen | `context.pop()` |
| Documentation | Custom Button | Opens documentation | Navigates to docs |
| API Reference | Custom Button | Shows API docs | Displays API info |
| Code Examples | Custom Button | Shows code samples | Displays examples |

---

## Widgets

### Product Card Widget
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| Wishlist Heart | IconButton | Toggles wishlist status | Updates wishlist state |
| Add to Cart | ElevatedButton | Adds product to cart | Shows success message |
| View Product | GestureDetector | Navigates to product detail | `ProductDetailScreen` |

### Product Grid Widget
| Button | Type | Function | Behavior |
|--------|------|----------|----------|
| View All | ElevatedButton | Shows all products | Expands product list |

### CTA Section Widget
| Button | Type | Function | Navigation Target |
|--------|------|----------|-------------------|
| Browse Products | ElevatedButton | Navigates to products | `/products` |
| Sign Up | OutlinedButton | Navigates to profile | `/profile` |

---

## Button State Management

### Loading States
- **Disabled State**: Buttons show loading indicator and disable interaction
- **Loading Text**: "Saving...", "Processing...", "Loading..."
- **Spinner**: CircularProgressIndicator for async operations

### Error Handling
- **Validation Errors**: Form buttons disabled until validation passes
- **Network Errors**: Retry buttons for failed operations
- **User Feedback**: SnackBar messages for success/error states

---

## Navigation Patterns

### Direct Navigation
- `Navigator.push()`: Forward navigation to new screens
- `Navigator.pop()`: Backward navigation to previous screens
- `Navigator.pushReplacement()`: Replace current screen

### Named Routes
- `/products`: Products listing screen
- `/cart`: Shopping cart screen
- `/checkout`: Checkout process screen
- `/profile`: User profile screen
- `/addresses`: Address management screen
- `/payment-methods`: Payment method management screen

### Service-Based Navigation
- `AppNavigation.navigate()`: Service-based routing (deprecated)
- `NavigationService.goToProducts()`: Service methods for specific routes

---

## Accessibility Features

### Button Labels
- **Semantic Labels**: Clear, descriptive button text
- **Icon Labels**: IconButton with tooltip or aria-label
- **Screen Reader**: Proper labeling for assistive technologies

### Touch Targets
- **Minimum Size**: 44x44 pixels for touch interactions
- **Spacing**: Adequate spacing between interactive elements
- **Visual Feedback**: Clear pressed states and hover effects

---

## Performance Considerations

### Button Optimization
- **Debouncing**: Prevents rapid-fire button presses
- **Loading States**: Prevents multiple submissions
- **Memory Management**: Proper disposal of button controllers

### State Updates
- **Provider Integration**: Efficient state management with Provider
- **Local State**: Minimal local state for UI interactions
- **Async Operations**: Proper handling of loading and error states

---

## Testing Guidelines

### Button Testing
- **Unit Tests**: Test button callbacks and state changes
- **Widget Tests**: Verify button rendering and interactions
- **Integration Tests**: Test complete user flows
- **Accessibility Tests**: Verify screen reader compatibility

### Test Coverage
- **Happy Path**: Normal button interactions
- **Edge Cases**: Disabled states, loading states
- **Error Scenarios**: Network failures, validation errors
- **Accessibility**: Screen reader, keyboard navigation

---

## Future Enhancements

### Planned Improvements
- **Animation**: Smooth button press animations
- **Haptic Feedback**: Tactile response on button press
- **Gesture Support**: Swipe and long-press actions
- **Custom Themes**: User-configurable button styles

### Technical Debt
- **Navigation Service**: Consolidate navigation patterns
- **Button Components**: Reusable button components
- **State Management**: Optimize provider usage
- **Performance**: Reduce button rebuild frequency

---

*This document was generated automatically and should be updated when new buttons are added or existing functionality changes.*
