fx_version 'cerulean'
game 'gta5'

author 'Javier David'
description 'Modern FiveM QBCore Delivery Job System with NUI Interface'
version '1.0.0'

lua54 'yes'

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'qb-core'
}

exports {
    'GetPlayerRoute',
    'IsPlayerOnDelivery'
}