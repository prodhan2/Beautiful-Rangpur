# Checkout Flow Diagram

## New Payment After Confirmation Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                         USER JOURNEY                                 │
└─────────────────────────────────────────────────────────────────────┘

┌──────────────────┐
│  Shopping Cart   │
│  or              │
│  Product Details │
└────────┬─────────┘
         │
         │ User clicks "Checkout" or "Buy Now"
         │
         ▼
┌────────────────────────────────────────────────────────────────────┐
│                    ORDER CONFIRMATION PAGE                          │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  📦 Order Summary                                            │  │
│  │  • Product name(s) and quantities                            │  │
│  │  • Individual prices                                         │  │
│  │  • Subtotal                                                  │  │
│  │  • Shipping charge                                           │  │
│  │  • Total amount                                              │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  📍 Delivery Address                                         │  │
│  │  • Phone Number (auto-filled from profile)                   │  │
│  │  • Delivery Area (pre-selected)                              │  │
│  │  • Full Address (editable)                                   │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  ℹ️  Info: "অর্ডার নিশ্চিত করার পর পেমেন্ট পেজে যাবেন"    │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │         [অর্ডার নিশ্চিত করুন - ৳1,234.56]                   │  │
│  └──────────────────────────────────────────────────────────────┘  │
└────────┬───────────────────────────────────────────────────────────┘
         │
         │ ✅ Validates phone (11 digits, starts with 01)
         │ ✅ Validates address (not empty)
         │ ✅ Passes confirmed details to payment page
         │
         ▼
┌────────────────────────────────────────────────────────────────────┐
│                         PAYMENT PAGE                                │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  📦 Order Summary (Read-only)                                │  │
│  │  • Shows confirmed order details                             │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  ✅ Delivery Address (Confirmed & Locked)                    │  │
│  │  ┌────────────────────────────────────────────────────────┐  │  │
│  │  │ ✅ ডেলিভারি ঠিকানা নিশ্চিত করা হয়েছে                │  │  │
│  │  └────────────────────────────────────────────────────────┘  │  │
│  │  • Phone Number 🔒 (locked)                                  │  │
│  │  • Delivery Area 🔒 (locked)                                 │  │
│  │  • Full Address 🔒 (locked)                                  │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  💳 Payment Method (User selects)                            │  │
│  │  ○ bKash                                                     │  │
│  │  ○ Nagad                                                     │  │
│  │  ○ Rocket                                                    │  │
│  │  ○ Credit/Debit Card                                         │  │
│  │  ○ Cash on Delivery                                          │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  💰 Payment Details                                          │  │
│  │  • Transaction ID (for mobile wallets)                       │  │
│  │  • Payment instructions                                      │  │
│  └──────────────────────────────────────────────────────────────┘  │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │         [Confirm Payment - ৳1,234.56]                        │  │
│  └──────────────────────────────────────────────────────────────┘  │
└────────┬───────────────────────────────────────────────────────────┘
         │
         │ ✅ Validates payment details
         │ ✅ Creates order in Firestore
         │ ✅ Clears cart
         │
         ▼
┌────────────────────────────────────────────────────────────────────┐
│                      ORDER SUCCESS PAGE                             │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  ✅ Order Placed Successfully!                               │  │
│  │  • Order details                                             │  │
│  │  • Tracking information                                      │  │
│  │  • Share order via WhatsApp                                  │  │
│  └──────────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────────┘
```

## Key Improvements

### 1. Two-Step Checkout Process
- **Step 1:** Order Confirmation (Review & Confirm Details)
- **Step 2:** Payment (Select Method & Complete Payment)

### 2. Data Flow

```
┌─────────────────┐
│  User Profile   │
│  (Firestore)    │
└────────┬────────┘
         │
         │ Auto-fill phone & address
         ▼
┌─────────────────────────┐
│ Order Confirmation Page │
│  • User reviews         │
│  • User edits if needed │
│  • User confirms        │
└────────┬────────────────┘
         │
         │ Pass confirmed details
         ▼
┌─────────────────────────┐
│    Payment Page         │
│  • Details locked 🔒    │
│  • User selects payment │
│  • User completes       │
└────────┬────────────────┘
         │
         │ Create order
         ▼
┌─────────────────────────┐
│   Firestore Orders      │
│   Collection            │
└─────────────────────────┘
```

### 3. Validation Points

```
Order Confirmation Page:
├── ✅ Phone: 11 digits, starts with "01"
├── ✅ Address: Not empty
└── ✅ Delivery area: Pre-selected

Payment Page:
├── ✅ Transaction ID (for mobile wallets)
├── ✅ Payment method selected
└── ✅ All order details confirmed
```

## Benefits Visualization

```
┌─────────────────────────────────────────────────────────────┐
│                    BEFORE vs AFTER                          │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  BEFORE (Old Flow):                                         │
│  Cart → Payment → Order Created                             │
│  ❌ No review step                                          │
│  ❌ Easy to make mistakes                                   │
│  ❌ Can't verify before payment                             │
│                                                             │
│  AFTER (New Flow):                                          │
│  Cart → Confirmation → Payment → Order Created              │
│  ✅ Review order first                                      │
│  ✅ Confirm details before payment                          │
│  ✅ Locked details prevent errors                           │
│  ✅ Professional checkout experience                        │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

## Mobile vs Web Layout

### Mobile Layout (Vertical)
```
┌─────────────────┐
│   App Bar       │
├─────────────────┤
│                 │
│  Order Summary  │
│                 │
├─────────────────┤
│                 │
│  Delivery       │
│  Address        │
│                 │
├─────────────────┤
│                 │
│  [Confirm]      │
│                 │
└─────────────────┘
```

### Web Layout (Horizontal)
```
┌─────────────────────────────────────────────────┐
│              App Bar                            │
├──────────────────────────┬──────────────────────┤
│                          │                      │
│  Order Summary           │  Sticky Panel        │
│                          │  ┌────────────────┐  │
│  Delivery Address        │  │ Order Total    │  │
│                          │  │ ৳1,234.56      │  │
│                          │  │                │  │
│                          │  │ [Confirm]      │  │
│                          │  └────────────────┘  │
│                          │                      │
└──────────────────────────┴──────────────────────┘
```

---

**Note:** This flow ensures users have full confidence in their order before making payment, reducing order errors and improving customer satisfaction.
