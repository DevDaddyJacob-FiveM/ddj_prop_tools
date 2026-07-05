function buildFavouritesMenu()
    local menu = MenuController:newUIMenu("Favourites")

	local dummyItem = UIMenuItem.New("dummyItem", "dummyItem")
	menu:AddItem(dummyItem)

    return menu
end