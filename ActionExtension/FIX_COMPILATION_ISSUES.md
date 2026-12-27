# Fix Compilation Issues

## Problem
The project won't compile because the Shared files need to be added to both targets.

## Solution: Add Shared Files to Targets

### Step 1: Add Shared Files to AppWithExtension Target

1. In Xcode, select the **Shared** folder in the Project Navigator
2. Select all 4 files in the Shared folder:
   - `AppGroupManager.swift`
   - `Logger.swift`
   - `NetworkService.swift`
   - `SharedDataModels.swift`
3. Open the **File Inspector** (right panel, first tab)
4. Under **Target Membership**, check:
   - ✅ **AppWithExtension**

### Step 2: Add Shared Files to ExtensionAction Target

1. With the same 4 files still selected
2. In the **File Inspector**, also check:
   - ✅ **ExtensionAction**

### Step 3: Clean and Build

1. Press **Cmd+Shift+K** to clean build folder
2. Press **Cmd+B** to build
3. If errors persist, try **Product → Clean Build Folder** (Cmd+Shift+K)

## Alternative: Add Files One by One

If selecting all files doesn't work:

1. Select `AppGroupManager.swift`
2. File Inspector → Target Membership → Check both targets
3. Repeat for each file:
   - `Logger.swift`
   - `NetworkService.swift`
   - `SharedDataModels.swift`

## Verification

After adding files to targets, you should see:
- ✅ No compilation errors
- ✅ Both targets can access Shared classes
- ✅ `Logger.shared`, `AppGroupManager.shared`, etc. are accessible

## Common Errors Fixed

- ❌ "Cannot find 'Logger' in scope" → Files not added to target
- ❌ "Cannot find 'AppGroupManager' in scope" → Files not added to target
- ❌ "Cannot find 'NetworkService' in scope" → Files not added to target
- ❌ "Cannot find 'SharedMessage' in scope" → Files not added to target

All these are fixed by adding the Shared files to both targets!
