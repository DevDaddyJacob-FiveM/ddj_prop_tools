function buildMainMenu()
    local menu = MenuController:newUIMenu("Main Menu")
	
    menu:AddItem(MenuController:getItem(MenuType.MAIN, "favouritesMenuItem", function()
        local item = UIMenuItem.New("Favourite Props", "Opens the list of favorited props")
        item:RightLabel(">>>")

        item.Activated = function(_menu, _item)
            _menu:SwitchTo(MenuController:getMenu(MenuType.FAVOURITES))
        end

        return item
    end))

	
    menu:AddItem(MenuController:getItem(MenuType.MAIN, "recentsMenuItem", function()
        local item = UIMenuItem.New("Recent Props", "Opens the list of recently used props")
        item:RightLabel(">>>")

        item.Activated = function(_menu, _item)
            _menu:SwitchTo(MenuController:getMenu(MenuType.RECENTS))
        end

        return item
    end))

	
    menu:AddItem(MenuController:getItem(MenuType.MAIN, "selectMenuItem", function()
        local item = UIMenuItem.New("Select Prop", "Opens the list of props to spawn")
        item:RightLabel(">>>")

        item.Activated = function(_menu, _item)
            _menu:SwitchTo(MenuController:getMenu(MenuType.SELECT))
        end

        return item
    end))

	
    menu:AddItem(MenuController:getItem(MenuType.MAIN, "settingsMenuItem", function()
        local item = UIMenuItem.New("Settings", "Opens the settings menu")
        item:RightLabel(">>>")

        item.Activated = function(_menu, _item)
            _menu:SwitchTo(MenuController:getMenu(MenuType.SETTINGS))
        end

        return item
    end))


    return menu
end