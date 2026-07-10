---
name: Efficient Commerce System
colors:
  surface: '#f8f9ff'
  surface-dim: '#cbdbf5'
  surface-bright: '#f8f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#eff4ff'
  surface-container: '#e5eeff'
  surface-container-high: '#dce9ff'
  surface-container-highest: '#d3e4fe'
  on-surface: '#0b1c30'
  on-surface-variant: '#414753'
  inverse-surface: '#213145'
  inverse-on-surface: '#eaf1ff'
  outline: '#717784'
  outline-variant: '#c1c6d5'
  surface-tint: '#005eb2'
  primary: '#0058a7'
  on-primary: '#ffffff'
  primary-container: '#0070d2'
  on-primary-container: '#f3f5ff'
  inverse-primary: '#a7c8ff'
  secondary: '#1b6d24'
  on-secondary: '#ffffff'
  secondary-container: '#a0f399'
  on-secondary-container: '#217128'
  tertiary: '#924000'
  on-tertiary: '#ffffff'
  tertiary-container: '#b85200'
  on-tertiary-container: '#fff3ee'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#d5e3ff'
  primary-fixed-dim: '#a7c8ff'
  on-primary-fixed: '#001b3b'
  on-primary-fixed-variant: '#004788'
  secondary-fixed: '#a3f69c'
  secondary-fixed-dim: '#88d982'
  on-secondary-fixed: '#002204'
  on-secondary-fixed-variant: '#005312'
  tertiary-fixed: '#ffdbca'
  tertiary-fixed-dim: '#ffb68e'
  on-tertiary-fixed: '#331200'
  on-tertiary-fixed-variant: '#773300'
  background: '#f8f9ff'
  on-background: '#0b1c30'
  surface-variant: '#d3e4fe'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 30px
    fontWeight: '700'
    lineHeight: 38px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
    letterSpacing: -0.01em
  title-sm:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: '0'
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
    letterSpacing: '0'
  body-sm:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
    letterSpacing: '0'
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.05em
  data-mono:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '500'
    lineHeight: 20px
    letterSpacing: -0.01em
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  unit: 4px
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  gutter: 12px
  margin-mobile: 16px
  margin-tablet: 24px
---

## Brand & Style

The brand personality of this design system is built on reliability, speed, and precision. It targets small-to-medium enterprise owners and retail staff who require a tool that feels like an extension of their physical workflow rather than a digital hurdle. 

The design style follows a **Corporate / Modern** aesthetic, prioritizing clarity and utility. It utilizes a high-density information architecture to minimize scrolling and maximize data visibility. The emotional response is one of "calm control"—even during peak business hours, the UI remains predictable, responsive, and trustworthy through consistent alignment and a restrained but purposeful use of color.

## Colors

The color palette is anchored by a deep **Primary Blue (#0070D2)**, chosen for its association with institutional stability and professionalism. This color is reserved for primary actions, active states, and brand-identifiable touchpoints.

- **Success Green (#2E7D32):** Used for "Complete Sale," "Paid," and positive inventory adjustments.
- **Warning Orange (#ED6C02):** Dedicated to low-stock alerts, pending payments, and cautionary system messages.
- **Neutral Grays:** A cool-toned slate scale is used for secondary text, borders, and backgrounds to maintain a clean, structured environment.
- **Surface Strategy:** The system uses a light-mode default with off-white backgrounds and pure white surfaces to define work areas clearly.

## Typography

This design system utilizes **Inter** for its exceptional readability in high-density environments and its neutral, systematic character. 

The type hierarchy is designed for rapid scanning. **Display and Headline** levels are used for totals and section headers. **Body-md** is the standard for product names and list items, while **Body-sm** handles metadata and secondary descriptions. A specific **Data-mono** style (utilizing Inter's tabular numbers feature) is recommended for SKU numbers, quantities, and pricing to ensure vertical alignment in data tables.

## Layout & Spacing

The layout philosophy follows a **Fluid Grid** model optimized for the 10-inch tablet standard and mobile handheld use. To achieve high density, the system uses a 4px base unit.

- **Grid:** A 12-column grid for tablets and a 4-column grid for mobile.
- **Density:** Padding within list items and table cells is kept tight (8px to 12px) to maximize the "above the fold" data visibility.
- **Safe Areas:** Generous 24px margins on the outer edges of tablet layouts prevent accidental touches near bezel edges.
- **Touch Targets:** Despite the high density, all interactive elements (buttons, checkboxes) maintain a minimum hit area of 44x44px.

## Elevation & Depth

To maintain a professional and efficient look, this design system uses **Tonal Layers** combined with **Low-contrast outlines**. This avoids the visual "noise" of heavy shadows while still providing clear object separation.

- **Level 0 (Background):** #F8FAFC.
- **Level 1 (Cards/Surface):** White background with a 1px solid border in a light neutral gray (#E2E8F0). No shadow.
- **Level 2 (Modals/Popovers):** White background with a soft, diffused ambient shadow (10% opacity, 12px blur) to indicate temporary overlay.
- **Active State:** Elements being dragged or interacted with use a subtle blue-tinted shadow to reinforce the primary brand color.

## Shapes

The shape language is **Soft (0.25rem)**. This provides a modern touch while maintaining the structured, "grid-like" feel necessary for an inventory management tool. 

- **Standard Elements:** Buttons, input fields, and checkboxes use a 4px (0.25rem) radius.
- **Large Elements:** Data containers and cards use a 8px (0.5rem) radius.
- **Search Bars:** These are the only exception, utilizing a fully rounded (pill-shaped) appearance to distinguish global navigation/search tools from static data fields.

## Components

### Buttons
Primary buttons use the Primary Blue with white text. Secondary buttons use a light gray ghost style with blue text. For "Delete" or "Void" actions, use a subtle red text button to prevent accidental triggers.

### Data Tables
Optimized for high-density inventory viewing. Use zebra-striping (alternating row colors) only when tables exceed 10 columns. Header cells should be sticky and use a light gray background to anchor the data during scrolling.

### Search Bars
Prominent at the top of every list view. Include a "Scan Barcode" icon button integrated directly into the right side of the search field for mobile/tablet efficiency.

### Lists (Mobile)
Use "Swipe-to-Action" patterns for common inventory tasks (e.g., swipe left to delete, swipe right to edit) to keep the UI clean while providing power-user shortcuts.

### Input Fields
Standardized height of 40px for desktop/tablet. Labels are always top-aligned for better vertical scanning. Use clear "Error" states with Warning Orange borders and supporting text.

### Chips/Badges
Small, low-profile status indicators (e.g., "In Stock," "Out of Stock"). Use light tinted backgrounds with dark text in the corresponding success or warning color.