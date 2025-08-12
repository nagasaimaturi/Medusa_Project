# Responsive Design Guide

This guide outlines best practices to prevent RenderFlex overflow issues and ensure the app works across different mobile screen sizes.

## Common Overflow Issues Fixed

### 1. Bottom Navigation Bars
**Problem**: Fixed height containers causing overflow on smaller screens.
**Solution**: Use `ConstrainedBox` with percentage-based max height.

```dart
// ❌ Bad - Fixed height
Container(
  height: 100,
  child: SafeArea(child: buttons),
)

// ✅ Good - Responsive height
ConstrainedBox(
  constraints: BoxConstraints(
    maxHeight: MediaQuery.of(context).size.height * 0.15,
  ),
  child: SafeArea(
    minimum: EdgeInsets.only(bottom: 8),
    child: buttons,
  ),
)
```

### 2. Text Overflow in Rows
**Problem**: Long text causing horizontal overflow.
**Solution**: Wrap text widgets in `Flexible` or use `overflow: TextOverflow.ellipsis`.

```dart
// ❌ Bad - Can overflow
Row(
  children: [
    Text('Very long product title that might overflow'),
    Text('Price'),
  ],
)

// ✅ Good - Prevents overflow
Row(
  children: [
    Flexible(
      child: Text(
        'Very long product title that might overflow',
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    ),
    Text('Price'),
  ],
)
```

### 3. Complex Layouts in Small Containers
**Problem**: Too many widgets in constrained spaces.
**Solution**: Use `Column` with `mainAxisSize: MainAxisSize.min` and `Flexible` children.

```dart
// ❌ Bad - Rigid layout
Column(
  children: [
    Container(height: 50, child: header),
    Container(height: 200, child: content),
    Container(height: 60, child: footer),
  ],
)

// ✅ Good - Flexible layout
Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    Flexible(child: header),
    Expanded(child: content),
    Flexible(child: footer),
  ],
)
```

## Best Practices Implemented

### 1. Responsive Containers
- Use percentage-based constraints instead of fixed heights
- Implement `SafeArea` with minimum padding for edge cases
- Add `ConstrainedBox` to prevent widgets from exceeding screen bounds

### 2. Flexible Layouts
- Wrap text in `Flexible` widgets within `Row`/`Column`
- Use `Expanded` for widgets that should take available space
- Set `mainAxisSize: MainAxisSize.min` for containers

### 3. Text Handling
- Always set `overflow: TextOverflow.ellipsis` for dynamic content
- Use `maxLines` to prevent vertical text overflow
- Consider responsive font sizes for very small screens

### 4. Button and Action Areas
- Reduce padding on smaller screens (16 → 14 → 12)
- Use flexible button layouts that adapt to content
- Ensure minimum touch targets (44x44 pixels)

## Screen Size Considerations

### Small Screens (< 350px width)
- Reduced font sizes (90% of original)
- Reduced padding (80% of original)
- More compact layouts

### Medium Screens (350-400px width)
- Slightly reduced font sizes (95% of original)
- Slightly reduced padding (90% of original)

### Large Screens (> 500px width)
- Increased font sizes (110% of original)
- Increased padding (110% of original)

## Tools for Testing

### 1. Flutter Inspector
Use the Flutter Inspector to identify overflow issues:
```bash
flutter run --debug
```

### 2. Different Device Simulators
Test on various screen sizes:
- iPhone SE (375x667)
- iPhone 8 (375x667)
- iPhone 12 Pro (390x844)
- Small Android (360x640)

### 3. Custom Screen Sizes
Use Device Preview package for testing:
```yaml
dependencies:
  device_preview: ^1.1.0
```

## Quick Fixes for Common Issues

### 1. RenderFlex Overflow
```dart
// Add this wrapper to any problematic Row/Column
Flexible(
  child: YourWidget(),
)
```

### 2. Bottom Sheet Overflow
```dart
// Use SafeArea with constraints
SafeArea(
  minimum: EdgeInsets.only(bottom: 8),
  child: ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.25,
    ),
    child: YourBottomSheet(),
  ),
)
```

### 3. Text Overflow
```dart
// Always add overflow handling
Text(
  'Your text content',
  overflow: TextOverflow.ellipsis,
  maxLines: 1, // or 2 for multi-line
)
```

## Implemented Solutions

### Cart Screen
- ✅ Responsive bottom action bar with height constraints
- ✅ Flexible text handling in cart items
- ✅ Constrained option badges to prevent overflow

### Checkout Screen
- ✅ Responsive bottom navigation with adaptive height
- ✅ Reduced button padding for smaller screens
- ✅ Flexible step indicator layout

### Order History Screen
- ✅ Flexible product detail layouts
- ✅ Responsive color/size badges
- ✅ Overflow-safe text handling

### Profile Screen
- ✅ Flexible recent orders layout
- ✅ Responsive order item details
- ✅ Safe text truncation

## Future Considerations

1. **Custom Responsive Widgets**: Use the provided `ResponsiveContainer`, `ResponsiveRow`, etc.
2. **Screen Orientation**: Test landscape mode on all screens
3. **Accessibility**: Ensure touch targets remain accessible
4. **Performance**: Monitor rebuild frequency with responsive widgets

## Testing Checklist

Before releasing, test on:
- [ ] iPhone SE (smallest common iOS device)
- [ ] Small Android devices (360x640)
- [ ] Medium screens (375x667)
- [ ] Large screens (> 400px width)
- [ ] Landscape orientation
- [ ] With system font scaling (accessibility)

## Debugging Overflow Issues

1. **Enable Debug Mode**: Add `debugPaintSizeEnabled = true` in main()
2. **Use Flutter Inspector**: Identify constraint violations
3. **Check Widget Tree**: Look for rigid containers
4. **Test Different Content**: Try with long text/many items
5. **Verify SafeArea**: Ensure proper bottom padding handling

Remember: Always prioritize user experience across all device sizes!
