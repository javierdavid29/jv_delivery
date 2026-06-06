Config = {}

Config.Debug = false

Config.NPC = {
    model = 'a_m_m_business_1',
    coords = vector3(425.5, -980.2, 29.4),
    heading = 180.0,
    scenario = 'WORLD_HUMAN_CLIPBOARD',
    interactionDistance = 2.5
}

Config.PaymentType = 'cash'
Config.RemovePackagesOnCancel = true

Config.Routes = {
    {
        id = 1,
        name = 'City Center Delivery',
        requiredJob = false,
        payment = 150,
        packageItem = 'package',
        requiredPackages = 3,
        locations = {
            {
                coords = vector3(100.5, -1000.2, 28.4),
                label = 'Cluckin Bell',
                deliveryDistance = 2.0
            },
            {
                coords = vector3(250.3, -950.8, 28.4),
                label = 'Vanilla Unicorn',
                deliveryDistance = 2.0
            },
            {
                coords = vector3(150.7, -850.5, 28.4),
                label = 'Fleeca Bank',
                deliveryDistance = 2.0
            }
        }
    },
    {
        id = 2,
        name = 'Industrial Zone Delivery',
        requiredJob = false,
        payment = 200,
        packageItem = 'package',
        requiredPackages = 4,
        locations = {
            {
                coords = vector3(1000.2, -1500.5, 28.4),
                label = 'Industrial Warehouse 1',
                deliveryDistance = 2.0
            },
            {
                coords = vector3(1100.8, -1450.2, 28.4),
                label = 'Industrial Warehouse 2',
                deliveryDistance = 2.0
            },
            {
                coords = vector3(950.5, -1400.3, 28.4),
                label = 'Industrial Warehouse 3',
                deliveryDistance = 2.0
            },
            {
                coords = vector3(1050.1, -1350.8, 28.4),
                label = 'Industrial Warehouse 4',
                deliveryDistance = 2.0
            }
        }
    },
    {
        id = 3,
        name = 'Suburban Delivery',
        requiredJob = 'delivery',
        payment = 250,
        packageItem = 'package',
        requiredPackages = 5,
        locations = {
            {
                coords = vector3(-500.2, 100.5, 28.4),
                label = 'Suburban House 1',
                deliveryDistance = 2.0
            },
            {
                coords = vector3(-450.8, 200.3, 28.4),
                label = 'Suburban House 2',
                deliveryDistance = 2.0
            },
            {
                coords = vector3(-550.5, 150.7, 28.4),
                label = 'Suburban House 3',
                deliveryDistance = 2.0
            },
            {
                coords = vector3(-400.2, 250.1, 28.4),
                label = 'Suburban House 4',
                deliveryDistance = 2.0
            },
            {
                coords = vector3(-480.8, 320.5, 28.4),
                label = 'Suburban House 5',
                deliveryDistance = 2.0
            }
        }
    }
}

Config.Strings = {
    nui_title = 'Delivery Service',
    nui_start_route = 'Start Route',
    nui_route_status = 'Route Status',
    nui_cancel_route = 'Cancel Route',
    nui_close_menu = 'Close Menu',
    nui_no_routes = 'No routes available',
    nui_current_route = 'Current Route',
    nui_select_route = 'Select a route to start',
    nui_completed = 'Completed',
    nui_remaining = 'Remaining',
    nui_confirm_cancel = 'Are you sure you want to cancel this route?',
    notify_route_started = 'Route started! Deliver %s packages.',
    notify_delivery_success = 'Package delivered! %s remaining.',
    notify_missing_package = 'You don\'t have the required package!',
    notify_route_completed = 'Route completed! You earned $%s.',
    notify_route_cancelled = 'Route cancelled.',
    notify_already_on_route = 'You are already on a delivery route!',
    notify_no_permission = 'You don\'t have permission to start this route.',
    notify_route_not_found = 'Route not found.',
    notify_missing_packages = 'You don\'t have enough packages!',
    notify_inventory_full = 'Your inventory is full!',
    chat_prefix = '^2[Delivery]^7 ',
    chat_help = 'Use /delivery to manage your deliveries'
}

Config.Blip = {
    sprite = 500,
    color = 3,
    scale = 0.8,
    label = 'Delivery Location'
}

Config.Marker = {
    type = 27,
    scale = vector3(2.0, 2.0, 2.0),
    color = { r = 0, g = 150, b = 255, a = 200 }
}

Config.NotifyType = 'success'
Config.NotifyPosition = 'top'
Config.NotifyDuration = 5000