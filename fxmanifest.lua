fx_version "cerulean"
lua54 "yes"
game "gta5"
use_experimental_fxv2_oal "yes"

author "DevDaddyJacob"
description "A FiveM script to place props in the world with precision"
version "1.0.0"

dependencies {
	"ddj_lib", -- version >= 1.1.1

	-- ScaleformUI version >= 5.8.1
	-- See: (https://github.com/manups4e/ScaleformUI/releases/tag/5.8.1)
	"ScaleformUI_Assets",
	"ScaleformUI_Lua",
}

shared_scripts {
	"@ddj_lib/shared/logging.lua",
	"@ddj_lib/imports/rpc.lua",
	"config.lua",
	"shared/utils.lua",
}

client_scripts {
	"client/utils.lua",
	"client/main.lua",
}

server_scripts {
	"server/main.lua",
}
