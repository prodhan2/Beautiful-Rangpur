# Payment Instructions Backend Integration

## Overview
Payment instructions (bKash, Nagad, Rocket, COD) are loaded from Google Sheets backend and cached locally for offline access.

## Google Sheet Structure

### Sheet URL
```
https://opensheet.elk.sh/1h9IjXUaHQatLTduaFU0f7U3F1q1YnhhYMyoleuGgiOQ/2
```

### Sheet Columns
| Column Name | Description | Example |
|-------------|-------------|---------|
| `area_name1` | First delivery area | "Rangpur Sadar" |
| `charge1` | Charge for area 1 | "60" |
| `area_name2` | Second delivery area | "Birampur" |
| `charge2` | Charge for area 2 | "80" |
| `contact_number` | Contact phone number | "01712345678" |
| `COD_instructions` | Cash on Delivery instructions | "কল করে কনফার্ম করুন" |
| `bKash_instructions` | bKash payment instructions | "Send money to: 01712345678" |
| `Nagad_instructions` | Nagad payment instructions | "Send money to: 01712345678" |
| `Rocket_instructions` | Rocket payment instructions | "Send money to: 01712345678" |
| `Local` | Charge type (0=fixed, 1=per-box) | "0" |

## How It Works

### 1. Data Loading Strategy
```
┌─────────────────────────────────────┐
│  App Starts                         │
└──────────┬──────────────────────────┘
           │
           ▼
┌─────────────────────────────────────┐
│  Check Memory Cache                 │
│  ✓ Found → Return Instantly         │
└──────────┬──────────────────────────┘
           │ Not Found
           ▼
┌─────────────────────────────────────┐
│  Check Disk Cache (SharedPrefs)     │
│  ✓ Found → Return Fast              │
│  + Refresh from Network (Background)│
└──────────┬──────────────────────────┘
           │ Not Found
           ▼
┌─────────────────────────────────────┐
│  Fetch from Google Sheet            │
│  (5 second timeout)                 │
│  ✓ Success → Save to Disk + Memory  │
│  ✗ Fail → Return Empty              │
└─────────────────────────────────────┘
```

### 2. Cache Layers

#### Memory Cache (Fastest)
- Stored in: `ShippingRulesCache._rules`
- Lifetime: Until app closes
- Speed: Instant (0ms)

#### Disk Cache (Fast)
- Stored in: SharedPreferences
- Key: `cached_shipping_rules`
- Lifetime: Permanent (until cleared)
- Speed: Fast (~10-50ms)

#### Network (Slow)
- Source: Google Sheets API
- Timeout: 5 seconds
- Speed: Slow (500-2000ms)

### 3. Code Implementation

#### ShippingRulesCache Class
```dart
class ShippingRulesCache {
  static final ShippingRulesCache instance = ShippingRulesCache._();
  
  List<ShippingRule>? _rules; // Memory cache
  
  Future<List<ShippingRule>> getRules() async {
    // 1. Memory hit → instant return
    if (_rules != null) return _rules!;
    
    // 2. Disk hit → fast return + background refresh
    final diskRules = await _loadFromDisk();
    if (diskRules != null && diskRules.isNotEmpty) {
      _rules = diskRules;
      _refreshFromNetwork(); // Background
      return _rules!;
    }
    
    // 3. Network fetch → wait for data
    return await _fetchAndSave();
  }
}
```

#### ShippingRule Model
```dart
class ShippingRule {
  final String areaName;
  final String charge;
  final String contactNumber;
  final String codInstructions;
  final String bKashInstructions;
  final String nagadInstructions;
  final String rocketInstructions;
}
```

## Usage in Payment Page

### Loading Instructions
```dart
// In payment page
final rule = widget.shippingRule;

// Get bKash instructions
final bkashInstructions = rule.bKashInstructions.isNotEmpty
    ? rule.bKashInstructions
    : 'Send to: ${rule.contactNumber}';

// Get Nagad instructions
final nagadInstructions = rule.nagadInstructions.isNotEmpty
    ? rule.nagadInstructions
    : 'Send to: ${rule.contactNumber}';

// Get Rocket instructions
final rocketInstructions = rule.rocketInstructions.isNotEmpty
    ? rule.rocketInstructions
    : 'Send to: ${rule.contactNumber}';

// Get COD instructions
final codInstructions = rule.codInstructions.isNotEmpty
    ? rule.codInstructions
    : 'কল করে কনফার্ম করুন: ${rule.contactNumber}';
```

### Display Instructions
```dart
Widget _buildMobileBankingInstructions() {
  String instruction = '';
  
  switch (_selectedPaymentMethod) {
    case 'bkash':
      instruction = widget.shippingRule.bKashInstructions;
      break;
    case 'nagad':
      instruction = widget.shippingRule.nagadInstructions;
      break;
    case 'rocket':
      instruction = widget.shippingRule.rocketInstructions;
      break;
  }
  
  return Container(
    child: Text(instruction),
  );
}
```

## Offline Support

### When Internet is Available ✅
1. First time: Fetches from Google Sheet (5s timeout)
2. Saves to disk cache
3. Next time: Loads from disk instantly
4. Refreshes from network in background

### When Internet is NOT Available ❌
1. Loads from disk cache (if available)
2. Shows cached instructions
3. No network call attempted
4. User can still complete order

## Data Flow Example

### Scenario 1: First Time User (Online)
```
User opens payment page
  ↓
No memory cache
  ↓
No disk cache
  ↓
Fetch from Google Sheet (2 seconds)
  ↓
Save to disk + memory
  ↓
Show instructions
```

### Scenario 2: Returning User (Online)
```
User opens payment page
  ↓
No memory cache (app restarted)
  ↓
Load from disk (50ms) ✓
  ↓
Show instructions immediately
  ↓
Refresh from Google Sheet in background
  ↓
Update cache if changed
```

### Scenario 3: Offline User
```
User opens payment page
  ↓
No memory cache
  ↓
Load from disk (50ms) ✓
  ↓
Show cached instructions
  ↓
No network call (offline)
```

## Benefits

### 1. Fast Loading ⚡
- Instant for returning users
- No waiting for network

### 2. Offline Support 📴
- Works without internet
- Uses cached data

### 3. Always Fresh 🔄
- Background refresh
- Latest data when online

### 4. Centralized Management 🎯
- Update Google Sheet
- All users get updates
- No app update needed

## Google Sheet Management

### How to Update Instructions

1. **Open Google Sheet**
   ```
   Sheet ID: 1h9IjXUaHQatLTduaFU0f7U3F1q1YnhhYMyoleuGgiOQ
   Sheet: Tab 2
   ```

2. **Edit Instructions**
   - Update `bKash_instructions` column
   - Update `Nagad_instructions` column
   - Update `Rocket_instructions` column
   - Update `COD_instructions` column
   - Update `contact_number` column

3. **Save Changes**
   - Changes are live immediately
   - Users will get updates on next app open
   - Background refresh updates existing users

### Example Sheet Data
```
| area_name1 | charge1 | contact_number | bKash_instructions | Nagad_instructions | COD_instructions |
|------------|---------|----------------|--------------------|--------------------|------------------|
| Rangpur   | 60      | 01712345678    | Send to 01712...   | Send to 01712...   | কল করুন 01712... |
| Birampur   | 80      | 01712345678    | Send to 01712...   | Send to 01712...   | কল করুন 01712... |
```

## Cache Management

### Clear Cache Programmatically
```dart
// Invalidate memory cache
ShippingRulesCache.instance.invalidate();

// Clear disk cache
final prefs = await SharedPreferences.getInstance();
await prefs.remove('cached_shipping_rules');
```

### Clear Cache from UI
```dart
// In Performance Settings Page
await PerformanceService().clearAllCache();
```

## Error Handling

### Network Timeout
- Timeout: 5 seconds
- Fallback: Use disk cache
- User impact: None (cached data shown)

### Invalid Data
- Validation: Check for empty fields
- Fallback: Use default messages
- Example: "Send to: [contact_number]"

### No Cache Available
- Show generic message
- Example: "পেমেন্ট সম্পন্ন করার পর Transaction ID দিন"

## Testing

### Test Scenarios

1. **First Install (Online)**
   - [ ] Instructions load from Google Sheet
   - [ ] Instructions display correctly
   - [ ] Data saved to cache

2. **Second Open (Online)**
   - [ ] Instructions load from cache instantly
   - [ ] Background refresh works
   - [ ] Updated data appears

3. **Offline Mode**
   - [ ] Instructions load from cache
   - [ ] No network errors
   - [ ] User can complete order

4. **Cache Clear**
   - [ ] Clear cache works
   - [ ] Next open fetches fresh data
   - [ ] No crashes

## Monitoring

### Check Cache Status
```dart
final stats = await PerformanceService().getPerformanceStats();
print('Cache size: ${stats['cache_size_mb']} MB');
print('Last cleanup: ${stats['last_cleanup']}');
```

### Debug Logging
```dart
// Enable in development
debugPrint('Loading shipping rules...');
debugPrint('Memory cache: ${_rules != null}');
debugPrint('Disk cache: ${diskRules != null}');
debugPrint('Network fetch: Starting...');
```

---

**Status:** ✅ Fully Implemented
**Backend:** Google Sheets
**Cache:** Memory + Disk (SharedPreferences)
**Offline:** Supported
**Update Method:** Background refresh
