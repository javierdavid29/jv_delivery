# JV_DELIVERY - Modern FiveM Delivery System

**A complete, production-ready delivery job system for QBCore with modern NUI interface and ox_lib integration.**

## Features

✅ Modern Glassmorphism NUI Interface  
✅ Configurable Delivery Routes  
✅ Job-Restricted & Public Routes  
✅ Server-Side Payment (Anti-Exploit)  
✅ ox_inventory Integration  
✅ GPS Waypoints & Markers  
✅ Progress Tracking  
✅ Route Cancellation  
✅ Player Route Tracking  
✅ Export Functions  
✅ Production-Ready Code  

## Dependencies

- `qb-core`
- `ox_lib`
- `ox_inventory`

## Installation

1. Download/Clone this resource
2. Place in your `resources` folder
3. Add to `server.cfg`: `ensure jv_delivery`
4. Add item to ox_inventory items.lua:

```lua
['package'] = {
    label = 'Package',
    weight = 1500,
    stack = true,
    image = 'box.png'
}
```

5. Start/Restart your server

## Configuration

Edit `config.lua` to:
- Change NPC location and model
- Add/modify delivery routes
- Set payment type (cash/bank)
- Configure package removal on cancel

## Commands

- `/delivery` - Open delivery menu
- `/deliverycancel` - Cancel current route
- `/deliveryinfo` - View available routes

## Version

v1.0.0