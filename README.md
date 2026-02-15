# Project AR - Wedding Decor AR Planner

An AR-powered app that lets wedding planners and couples visualize wedding decor items in real space using **Augmented Reality** with ARKit and RealityKit. Browse products, build a cart, then place tables, chairs, backdrops, and centerpieces directly onto your venue floor/walls through the camera.

---

## Platform & Requirements

| Requirement | Details |
|---|---|
| **Device** | iPad or iphone with LiDAR sensor  |
| **iOS Version** | iOS 18.0 or later |
| **Xcode** | 16.0+ |
| **Swift** | 5.9 |
| **Frameworks** | ARKit, RealityKit, SwiftUI |
| **Build Tool** | XcodeGen (`project.yml`) or open `.xcodeproj` directly |

> **Note:** This app targets iPad only (`TARGETED_DEVICE_FAMILY: 2`). It requires a physical device with a LiDAR sensor for AR features — the AR preview will not work in Simulator.

---

## Features

### Product Catalog
- 6 categories: **Tablecloths & Overlays**, **Chair Covers & Sashes**, **Centerpieces & Vases**, **Backdrops & Arches**, **Runners & Napkins**, **Other Decorations**
- Each product has a name, color (hex), price, and description
- Product cards display custom SF Symbol icons and color swatches per category
- Currently uses **programmatic visuals** (SF Symbols + SwiftUI shapes) — no product photos yet (see [Planned: Image Upload](#planned-image-upload-feature) below)

### Event Setup
- Enter guest count via direct number input field with +/- stepper buttons
- Quick presets: Intimate (30), Small (75), Medium (150), Large (250), Grand (400)
- Auto-calculates recommended table count based on guests per table

### Cart
- Add products with quantities
- View subtotals and total price
- Edit quantities or remove items before entering AR

### AR Preview (Core Feature)
- **Full camera view** with coaching overlay (guides you to scan floor)
- **Horizontal plane detection** (floors) and **vertical plane detection** (walls)
- **LiDAR mesh reconstruction** for occlusion (objects hide behind real furniture)
- **User-controlled placement**:
  1. Select an item from your cart in the bottom panel
  2. Tap on a detected surface to place it
  3. Counter updates: `0/7 → 1/7 → 2/7`
  4. Switch items anytime — place in any order you want
- **3D models per category**:
  - **Tables**: Cylinder tabletop + leg, colored with tablecloth color
  - **Backdrops**: Tall box (2.5m × 3m), colored
  - **Chairs**: Seat + backrest + legs
  - **Centerpieces**: Base plate + stem + decorative sphere
  - **Other items**: Colored cube placeholder
- **Delete Mode**: Toggle on, tap any placed object to remove it (counter decrements)
- **Clear All**: Remove everything and reset all counters
- **Gestures**: Drag to reposition, pinch to resize any placed object
- **Grounding shadows** on all placed objects for realism

---

## Project Structure

```
ProjectAR/
├── project.yml                    # XcodeGen project definition
├── Info.plist                     # App permissions (camera, AR)
├── WeddingFinesse/                # Source code module
│   ├── App/
│   │   └── WeddingFinesseApp.swift       # App entry point, environment objects
│   ├── AR/
│   │   ├── ARContainerView.swift         # UIViewRepresentable wrapping ARView
│   │   ├── ARSessionManager.swift        # AR session config, plane detection delegate
│   │   └── PlacementManager.swift        # 3D model creation, placement, deletion
│   ├── Extensions/
│   │   └── Color+Hex.swift               # SwiftUI Color from hex string
│   ├── Models/
│   │   ├── CartItem.swift                # Cart item with placedCount tracking
│   │   ├── Category.swift                # ProductCategory enum (6 categories)
│   │   ├── EventSetup.swift              # Event config constants
│   │   ├── Product.swift                 # Product model + sfSymbol computed property
│   │   └── ProductStore.swift            # Default product catalog data
│   ├── Resources/
│   │   └── ProductData.json              # Product data (JSON)
│   ├── Theme/
│   │   └── Theme.swift                   # App color palette (gold/cream wedding theme)
│   ├── ViewModels/
│   │   ├── ARViewModel.swift             # AR state (lightweight)
│   │   ├── CartViewModel.swift           # Cart operations (add, remove, update qty)
│   │   └── EventViewModel.swift          # Guest count, table recommendations
│   ├── Views/
│   │   ├── ARPreviewView.swift           # AR screen with cart selector + delete mode
│   │   ├── CartView.swift                # Cart list with totals
│   │   ├── EventSetupView.swift          # Guest count input + presets
│   │   ├── MainView.swift                # NavigationSplitView sidebar + detail
│   │   └── ProductSelectionView.swift    # Product grid with rich visual cards
│   └── Assets.xcassets/
│       ├── AccentColor.colorset/
│       └── AppIcon.appiconset/
```

---

## How to Build & Run

1. **Clone or download** this project
2. Open `WeddingFinesse.xcodeproj` in **Xcode 16+**
   - Or if you have [XcodeGen](https://github.com/yonaskolb/XcodeGen), run `xcodegen generate` from the project root to regenerate
3. Select your **iPad** as the run destination (not Simulator)
4. Set your **Development Team** in Signing & Capabilities
5. **⌘R** to build and run

---

## How to Use the App

1. **Event Setup** → Enter guest count → See recommended table count
2. **Products** → Browse categories → Tap "Add" on items you want → Set quantities
3. **Cart** → Review your selections and totals
4. **AR Preview** → Tap "Preview in AR" from the cart screen
   - Wait for floor detection (coaching overlay guides you)
   - Tap a product card at the bottom to select it
   - Tap on the floor/wall to place it
   - Repeat for all items, in any order
   - Use **Delete Mode** to remove misplaced items
   - Drag objects to reposition, pinch to resize
   - Tap **Done** when finished

---

## Current Limitations & Known Issues

- **No product images**: Products use SF Symbols and programmatic SwiftUI shapes instead of real photos. See the planned upload feature below.
- **No saved sessions**: AR placements are not persisted — exiting AR clears everything.
- **Simplified 3D models**: Tables, chairs, etc. are basic geometric shapes (cylinders, boxes), not detailed 3D models.
- **LiDAR required**: AR features need a LiDAR-equipped iPad. Without LiDAR, plane detection is slower and mesh occlusion won't work.

---

## Planned: Image Upload Feature

Currently, products don't have real photos — they show generated icons. A future update should add an **upload button** so users can:

1. **Upload product images** (photos of their actual tablecloths, backdrops, chair covers, etc.)
2. **View them in the product cards** as real thumbnails instead of SF Symbols
3. **Preview uploaded images as textures** on the 3D AR objects (e.g., upload a floral backdrop image → see it on the backdrop rectangle in AR)

### Prompt for implementing this feature:

> **Prompt to give your AI assistant:**
>
> Add an image upload feature to the Project AR app:
>
> 1. **Product model change**: Add an optional `imageData: Data?` field to the `Product` struct. Also add an optional `imageURL: String?` for referencing local file paths.
>
> 2. **Upload button on ProductCard**: Each product card should have a small camera/upload icon button. Tapping it opens a `PHPickerViewController` (photo library) or camera to select/take a photo. Save the picked image data to the product.
>
> 3. **Display uploaded images**: If a product has `imageData`, show the image as the card thumbnail instead of the SF Symbol placeholder. Use `Image(uiImage: UIImage(data: imageData)!)` with `.resizable().aspectRatio(contentMode: .fill)` clipped to the card frame.
>
> 4. **AR texture mapping**: When placing a product in AR that has an uploaded image, apply the image as a texture on the 3D model's material. For example:
>    - Backdrop: Use the uploaded image as the front face texture of the box
>    - Tablecloth: Use the image as the top cylinder face texture
>    - Use `SimpleMaterial` with `try! TextureResource.generate(from: cgImage, options: .init(semantic: .color))` to create the texture from the uploaded image.
>
> 5. **Persistence**: Save uploaded images to the app's Documents directory so they survive app restarts. Store the file path in `imageURL` on the Product model.
>
> 6. **Cart preview**: On the cart screen, show the uploaded image thumbnail next to each item if available.
>
> 7. **UI details**:
>    - Upload button: small camera icon overlay on bottom-right of the product card
>    - Show a loading spinner while the image processes
>    - Allow removing/replacing an uploaded image
>    - Compress images before saving (max 1024px width, JPEG 0.7 quality)
>
> Files to modify: `Product.swift`, `ProductSelectionView.swift`, `PlacementManager.swift`, `CartView.swift`, `ProductStore.swift`
> New files: `ImagePickerView.swift` (UIViewControllerRepresentable for PHPicker), `ImageManager.swift` (save/load/delete images from Documents)

---

## Tech Stack

| Component | Technology |
|---|---|
| **UI Framework** | SwiftUI |
| **AR Engine** | ARKit + RealityKit |
| **3D Rendering** | RealityKit (ModelEntity, AnchorEntity) |
| **Plane Detection** | ARWorldTrackingConfiguration |
| **Depth/Mesh** | LiDAR scene reconstruction |
| **Shadows** | GroundingShadowComponent (iOS 18+) |
| **Gestures** | UITapGestureRecognizer + RealityKit entity gestures |
| **Project Gen** | XcodeGen (project.yml) |
| **Min Deployment** | iOS 18.0 |
| **Device** | iPad only |

---

## Color Theme

The app uses a warm wedding-inspired palette:

| Name | Hex | Usage |
|---|---|---|
| Primary | `#8B7355` | Buttons, icons |
| Accent | `#C9A86C` | Gold highlights, selected states |
| Background | `#FAF8F5` | Page backgrounds |
| Card BG | `#FFFFFF` | Card surfaces |
| Text Primary | `#2C2C2C` | Headings, labels |
| Text Secondary | `#6B6B6B` | Subtitles, hints |
| Destructive | `#C0392B` | Delete actions |

---

