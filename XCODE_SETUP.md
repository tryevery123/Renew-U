# Xcode Project Setup Guide

## 📝 Files to Add to Xcode

All files have been created in the correct folders. You now need to add them to your Xcode project.

### **Step-by-Step Instructions**

#### 1. **Open Your Project**
```bash
open Renew-U.xcodeproj
```

#### 2. **Add New Groups to Xcode**
Right-click on the `Renew-U` folder in Xcode's Project Navigator and create these groups:
- Models
- Services
- ViewModels
- Views

#### 3. **Add Files by Dragging**

**Models Group:**
- Drag `Renew-U/Models/BibleVerse.swift`
- Drag `Renew-U/Models/EmotionCategory.swift`
- Drag `Renew-U/Models/JournalEntryModel.swift`

**Services Group:**
- Drag `Renew-U/Services/BibleService.swift`
- Drag `Renew-U/Services/PersistenceService.swift`
- `AIService.swift` should already be there (we moved it)

**ViewModels Group:**
- Drag `Renew-U/ViewModels/HomeViewModel.swift`
- Drag `Renew-U/ViewModels/ExploreViewModel.swift`

**Views Group:**
- Drag `Renew-U/Views/HomeView.swift`
- Drag `Renew-U/Views/ExploreView.swift`
- Drag `Renew-U/Views/ProfileView.swift`
- Drag `Renew-U/Views/SharedComponents.swift`
- `JournalView.swift` and `DesignSystem.swift` should already be added

#### 4. **Add Bible Text File**
- Drag `Renew-U/Holy Bible (NIV).txt` into the `Renew-U` folder in Xcode
- **IMPORTANT**: Make sure "Renew-U" target is checked in Target Membership

#### 5. **Verify Target Membership**
For each file, click on it and check the File Inspector (right panel):
- Ensure "Renew-U" is checked under "Target Membership"

---

## 🔨 Build & Test

### **Clean Build**
```
Product > Clean Build Folder (⌘⇧K)
```

### **Build**
```
Product > Build (⌘B)
```

### **Run**
```
Product > Run (⌘R)
```

---

## ⚠️ Common Issues

### **"Cannot find type 'BibleVerse' in scope"**
**Solution**: Make sure all Model files are added to Xcode with correct target membership

### **"Cannot find 'BibleService' in scope"**
**Solution**: Verify Services files are in the project

### **"Failed to load Bible text"**
**Solution**: Check that `Holy Bible (NIV).txt` is:
1. In the Xcode project
2. Has target membership for Renew-U
3. Is being bundled with the app

### **SwiftData errors**
**Solution**: Ensure you're targeting iOS 17.0+ in project settings

---

## ✅ Quick Checklist

- [ ] All files in Models folder added to Xcode
- [ ] All files in Services folder added to Xcode
- [ ] All files in ViewModels folder added to Xcode
- [ ] All files in Views folder added to Xcode
- [ ] Bible text file added with correct target
- [ ] Clean build successful
- [ ] App runs without crashes
- [ ] Bible search works in Home tab
- [ ] Journal entries save/load correctly

---

## 📂 Final Project Structure in Xcode

```
Renew-U/
├── 📁 Models
│   ├── BibleVerse.swift
│   ├── EmotionCategory.swift
│   └── JournalEntryModel.swift
├── 📁 Services
│   ├── AIService.swift
│   ├── BibleService.swift
│   └── PersistenceService.swift
├── 📁 ViewModels
│   ├── HomeViewModel.swift
│   └── ExploreViewModel.swift
├── 📁 Views
│   ├── HomeView.swift
│   ├── ExploreView.swift
│   ├── ProfileView.swift
│   ├── JournalView.swift
│   ├── SharedComponents.swift
│   └── DesignSystem.swift
├── ContentView.swift
├── Renew_UApp.swift
├── Secrets.swift
├── Holy Bible (NIV).txt
└── 📁 Assets.xcassets
```

---

## 🎉 You're Done!

Your refactored app is ready to use with:
- ✨ Clean architecture
- 📖 Full Bible integration
- 🤖 Enhanced AI
- 💾 Proper data persistence

Enjoy your newly organized codebase!
