fx_version "cerulean"
lua54 "yes"
game "gta5"
use_experimental_fxv2_oal "yes"

author "DevDaddyJacob"
description "A FiveM script to place props in the world with precision"
version "1.0.0"

dependencies {
	"ddj_lib", -- version >= 1.2.0

	-- ScaleformUI version >= 5.8.1
	-- See: (https://github.com/manups4e/ScaleformUI/releases/tag/5.8.1)
	"ScaleformUI_Assets",
	"ScaleformUI_Lua",
}

shared_scripts {
	"@ddj_lib/shared/logging.lua",
	"@ddj_lib/shared/types.lua",
	"@ddj_lib/imports/rpc.lua",
	"shared/table.lua",
	"config.lua",
}

client_scripts {
	"@ScaleformUI_Lua/ScaleformUI.lua",
	"@ddj_lib/shared/dataview.lua",
	"@ddj_lib/client/gizmo.lua",
	"@ddj_lib/client/input.lua",
	"client/utils.lua",
	"client/menus/controller.lua",
	"client/menus/menuFavourites.lua",
	"client/menus/menuMain.lua",
	"client/menus/menuPropCategoriesFilter.lua",
	"client/menus/menuRecents.lua",
	"client/menus/menuSelect.lua",
	"client/menus/menuSettings.lua",
	"client/main.lua",
	"client/dev.lua",
}

server_scripts {
	"server/props.lua",
	"props/*.lua",
	"server/main.lua",
}
