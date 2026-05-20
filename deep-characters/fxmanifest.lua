fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'locales/locales.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}

ui_page 'web/index.html'

files {
    "web/index.html",
    "web/index.css",
    "web/*.js",
    "locales/*.json",
    "data/characters.json"
}

dependencies {
    'ox_lib',
    'qbx_core',
    'spawnmanager',
}
