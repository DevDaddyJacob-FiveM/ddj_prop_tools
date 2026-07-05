function buildSettingsMenu()
    local menu = MenuController:newUIMenu("Settings")

	local dummyItem = UIMenuItem.New("dummyItem", "dummyItem")
	menu:AddItem(dummyItem)

    return menu
end