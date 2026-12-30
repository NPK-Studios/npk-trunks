fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'NPKStudios [www.npkstudios.pl]'
description 'NPKStudios - Trunks'
version '1.0.0'

dependencies {
    '/server:5848',
    '/onesync',
    'npk-bridge',
    'ox_lib',
}

shared_scripts {
    '@ox_lib/init.lua',
    '@npk-bridge/imports.lua',
    'shared/config.lua',
}

client_scripts {
    'modules/locale/client.lua',
    'modules/editable/client.lua',
    'modules/main/client.lua',
}

server_scripts {
    'modules/locale/server.lua',
    'modules/main/server.lua',
    'modules/offsets/server.lua',
}

ui_page 'web/dist/index.html'

files {
    'web/dist/**',
    'locales/*.json',
}

escrow_ignore {
    'shared/config.lua',
}
