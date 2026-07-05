PropMenu = setmetatable({
    _menuStore = {},
    _store = {},
    _preview = {
        deadHandles = {},
        handle = nil,
        modelHash = nil,
        texture = nil,
    }
}, PropMenu)
PropMenu.__index = PropMenu
PropMenu.__call = function()
    return "PropMenu"
end

local function toMenuTerm(menu)
    if menu == nil then
        return "mainMenu"
    end
    
    local lowerMenuIn = menu:lower()
    if lowerMenuIn == "favouritesmenu" or lowerMenuIn == "favourites" then
        return "favouritesMenu"
    elseif lowerMenuIn == "recentsmenu" or lowerMenuIn == "recents" then
        return "recentsMenu"
    elseif lowerMenuIn == "selectmenu" or lowerMenuIn == "select" then
        return "selectMenu"
    elseif lowerMenuIn == "settingsmenu" or lowerMenuIn == "settings" then
        return "settingsMenu"
    elseif lowerMenuIn == "mainmenu" or lowerMenuIn == "main" then
        return "mainMenu"
    elseif lowerMenuIn == "propcategoriesfiltermenu" then
        return "propCategoriesFilterMenu"
    end

    return "unknown"
end

local function getMenuItem(menu, item, createFunc)
    PropMenu._menuStore.menuItems = PropMenu._menuStore.menuItems or {}
    
    local menuTerm = toMenuTerm(menu)
    PropMenu._menuStore.menuItems[menuTerm] = PropMenu._menuStore.menuItems[menuTerm] or {}

    if PropMenu._menuStore.menuItems[menuTerm][item] == nil then
        logger:debug("Building item '%s' for menu '%s'", item, menu)
        PropMenu._menuStore.menuItems[menuTerm][item] = createFunc()
    end

    return PropMenu._menuStore.menuItems[menuTerm][item]
end

local function newUIMenu(menuName)
    local menu = UIMenu.New("Prop Manipulator", menuName, 50, 50, false, "commonmenu", "interaction_bgd", false)
    menu:MaxItemsOnScreen(9)
    menu:AnimationEnabled(false)
    menu:Enabled3DAnimations(false)
    menu:AnimationType(MenuAnimationType.LINEAR)
	menu:BuildingAnimation(MenuBuildingAnimation.NONE)
	menu:ScrollingType(MenuScrollingType.CLASSIC)
    menu:MouseSettings(false, true, true, false, true)

    return menu
end

local function buildFavouritesMenu()
    local menu = newUIMenu("Favourite Props")
	local dummyItem = UIMenuItem.New("dummyItem", "dummyItem")
	menu:AddItem(dummyItem)

    return menu
end

local function buildRecentsMenu()
    local menu = newUIMenu("Recent Props")
	local dummyItem = UIMenuItem.New("dummyItem", "dummyItem")
	menu:AddItem(dummyItem)

    return menu
end

local function buildSelectMenu()
    local MENU_TERM = "selectMenu"
    local menu = newUIMenu("Select Prop")
    

    -- Set storage variables
    PropMenu._store.lastSelectMenuIndex = 0
    PropMenu._store.searchText = ""
    PropMenu._store.filtersShown = false
    PropMenu._store.sortByValues = { "Name", "Number", "Total Variants" }
    PropMenu._store.sortByIndex = 1
    PropMenu._store.sortOrderValues = { "Ascending", "Desending" }
    PropMenu._store.sortOrderIndex = 1
    PropMenu._store.maxPropPage = 1
    PropMenu._store.currentPropPage = 1
    PropMenu._store.propItems = {}
    PropMenu._store.filteredPropItems = {}
    PropMenu._store.propCategories = {}


    -- Pre fill the categories table
    for _, prop in ipairs(Props) do
        logger:debug(("Adding flags from prop '%s'"):format(prop.name))
        for __, flag in ipairs(prop.flags) do
            logger:debug(("Adding flag '%s'"):format(flag))
            PropMenu._store.propCategories[flag] = true
        end
    end


    -- Utility functions for later use
    local updateDividerItem = function()
        local item = getMenuItem(MENU_TERM, "dividerItem", function() return nil end)
        local propCount = #PropMenu._store.filteredPropItems
        local allowedSlots = 9 - (PropMenu._store.filtersShown == true and 6 or 3)
        local neededPages = math.max(math.ceil(propCount / allowedSlots), 1)
        PropMenu._store.maxPropPage = neededPages

        item:Label(("%d Props (Page %d/%d)"):format(propCount, PropMenu._store.currentPropPage, neededPages))
        menu:RefreshMenu(true)
    end
    PropMenu._store.updateDividerItem = updateDividerItem

    local filterPropItems = function()
        PropMenu._store.filteredPropItems = {}

        for _, item in ipairs(PropMenu._store.propItems) do
            local itemData = item:ItemData() or {}

            -- Handle category filters
            local hasCategoryMatch = false
            for __, flag in ipairs(itemData.flags or {}) do
                if PropMenu._store.propCategories[flag] == true then
                    hasCategoryMatch = true
                    break
                end
            end

            -- Handle name matching
            local nameMatches = true
            if PropMenu._store.searchText ~= "" and PropMenu._store.searchText ~= nil then
                nameMatches = (string.find(item:Label(), PropMenu._store.searchText) ~= nil)
            end

            logger:debug("Prop Item '%s' Filter: hasCategoryMatch=%s; nameMatches=%s;", item:Label(), tostring(hasCategoryMatch), tostring(nameMatches))
            if hasCategoryMatch == true and nameMatches == true then
                PropMenu._store.filteredPropItems[#PropMenu._store.filteredPropItems + 1] = item
            end

            ::continue::
        end

        -- Sort the items
        if PropMenu._store.sortByIndex == 1 then -- Name
            if PropMenu._store.sortOrderIndex == 1 then -- Asc
                table.sort(PropMenu._store.filteredPropItems, function(a, b) return a:Label():upper() < b:Label():upper() end)
            elseif PropMenu._store.sortOrderIndex == 2 then -- Desc
                table.sort(PropMenu._store.filteredPropItems, function(a, b) return a:Label():upper() > b:Label():upper() end)
            end
            
        elseif PropMenu._store.sortByIndex == 2 then -- Number
            if PropMenu._store.sortOrderIndex == 1 then -- Asc
                table.sort(PropMenu._store.filteredPropItems, function(a, b) return a:ItemData().propNum < b:ItemData().propNum end)
            elseif PropMenu._store.sortOrderIndex == 2 then -- Desc
                table.sort(PropMenu._store.filteredPropItems, function(a, b) return a:ItemData().propNum > b:ItemData().propNum end)
            end

        elseif PropMenu._store.sortByIndex == 3 then -- Total Variations
            if PropMenu._store.sortOrderIndex == 1 then -- Asc
                table.sort(PropMenu._store.filteredPropItems, function(a, b) return #a.Items < #b.Items end)
            elseif PropMenu._store.sortOrderIndex == 2 then -- Desc
                table.sort(PropMenu._store.filteredPropItems, function(a, b) return #a.Items > #b.Items end)
            end

        end

        logger:debug("Filtered Items Count: %d", #PropMenu._store.filteredPropItems)
    end
    PropMenu._store.filterPropItems = filterPropItems

    local setPropItems = function(pageNum) 
        pageNum = math.min(math.max(pageNum or 1, 1), PropMenu._store.maxPropPage)
        PropMenu._store.currentPropPage = pageNum
        local preDividerSlots = PropMenu._store.filtersShown == true and 6 or 3
        local allowedSlots = 9 - preDividerSlots
        local firstSlot = PropMenu._store.filtersShown == true and 7 or 4
        local firstIndex = 1 + (allowedSlots * (pageNum - 1))

        -- Clear out the old prop items
        while #menu.Items > preDividerSlots do
            logger:debug("Removing %d", #menu.Items)
            menu:RemoveItemAt(#menu.Items)
        end
        
        -- Add new prop items
        local itemsAdded = 0
        for i = firstIndex, firstIndex + allowedSlots - 1, 1 do
            if PropMenu._store.filteredPropItems[i] ~= nil then
                logger:debug("Adding %s (%d)", PropMenu._store.filteredPropItems[i]:Label(), i)
                menu:AddItem(PropMenu._store.filteredPropItems[i])
            end
        end

        menu:RefreshMenu(true)
    end
    PropMenu._store.setPropItems = setPropItems


    -- Create the menu items for each prop registered
    local propItemsIndex = 1
    for propNum, prop in ipairs(Props) do
        local variantNames = {}
        for _, variant in ipairs(prop.variants) do
            variantNames[#variantNames + 1] = variant.name
        end

        PropMenu._store.propItems[propItemsIndex] = getMenuItem(MENU_TERM, ("propItem%d"):format(propNum), function()
            local makeDescription = function(_index)
                local description = ("~h~Variations (%d/%d)~h~: "):format(_index, #variantNames)
                
                for i = 1, #variantNames, 1 do
                    if i == _index then
                        description = description .. ("~g~%s~s~"):format(variantNames[i])
                    else
                        description = description .. ("%s"):format(variantNames[i])
                    end

                    if i < #variantNames then
                        description = description .. ", "
                    end
                end

                return description
            end
            
            local item = UIMenuListItem.New(prop.name, variantNames, 1, makeDescription(1))
            
            local itemData = item:ItemData()
            itemData.flags = prop.flags
            itemData.propNum = propNum

            item.OnListChanged = function(_menu, _item, _index)
                _item:Description(makeDescription(_index))
                menu:RefreshMenu(true)

                local _itemData = _item:ItemData()
                local _prop = Props[_itemData.propNum]
                local _propVariation = _prop.variants[_item._Index]
                logger:debug("Previewing hash from item list change")
                PropMenu:preview(_propVariation.hash)
            end
            
            return item
        end)

        propItemsIndex = propItemsIndex + 1
    end

	
    -- Create the search item
    menu:AddItem(getMenuItem(MENU_TERM, "searchItem", function()
        local item = UIMenuItem.New("Search", "Search for a prop's name")
        item:RightLabel(PropMenu._store.searchText)

        item.Activated = function(_menu, _item)
            PropMenu._store.searchText = Citizen.Await(getUserInputAsync("Search For A Prop", PropMenu._store.searchText or "", 20))
            _item:RightLabel(PropMenu._store.searchText)

            _menu:RefreshMenu(true)
            filterPropItems()
            updateDividerItem()
            setPropItems()
        end

        return item
    end))


    -- Create the toggle filter
    menu:AddItem(getMenuItem(MENU_TERM, "toggleFiltersItem", function()
        local item = UIMenuItem.New(
            -- "Toggle Filters", 
            ("%s Filters"):format(PropMenu._store.filtersShown == true and "Hide" or "Show"),
            ("%s the filter options"):format(PropMenu._store.filtersShown == true and "Hide" or "Show")
        )

        item.Activated = function(_menu, _item)
            PropMenu._store.filtersShown = not PropMenu._store.filtersShown
            _item:Label(("%s Filters"):format(PropMenu._store.filtersShown == true and "Hide" or "Show"))
            _item:Description(("%s the filter options"):format(PropMenu._store.filtersShown == true and "Hide" or "Show"))
            
            local _propCategoriesItem = getMenuItem(MENU_TERM, "propCategoriesItem", function() return nil end)
            local _sortByItem = getMenuItem(MENU_TERM, "sortByItem", function() return nil end)
            local _sortOrderItem = getMenuItem(MENU_TERM, "sortOrderItem", function() return nil end)

            if PropMenu._store.filtersShown == true then
                local baseIndex = _menu:CurrentSelection()
                _menu:AddItemAt(_propCategoriesItem, baseIndex + 1)
                _menu:AddItemAt(_sortByItem, baseIndex + 2)
                _menu:AddItemAt(_sortOrderItem, baseIndex + 3)
            else 
                _menu:RemoveItem(_propCategoriesItem)
                _menu:RemoveItem(_sortByItem)
                _menu:RemoveItem(_sortOrderItem)
            end

            _menu:CurrentSelection(2)
            filterPropItems()
            updateDividerItem()
            setPropItems()
        end

        return item
    end))


    -- Create the prop categories filter item
    local propCategoriesItem = getMenuItem(MENU_TERM, "propCategoriesItem", function()
        local item = UIMenuItem.New("Prop Categories", "Select the which prop categories appear in the list")
        item:RightLabel(">>>")

        item.Activated = function(_menu, _item)
            _menu:SwitchTo(PropMenu:getMenu("propCategoriesFilterMenu"))
        end

        return item
    end)

    if PropMenu._store.filtersShown == true then
        menu:AddItem(propCategoriesItem)
    end


    -- Create the sort by filter item
    local sortByItem = getMenuItem(MENU_TERM, "sortByItem", function()
        local item = UIMenuListItem.New("Sort By", PropMenu._store.sortByValues, PropMenu._store.sortByIndex, "Select how the list of props is sorted")

        item.OnListChanged = function(_menu, _item, _index)
            logger:debug("Switching sort by to: %s", _item.Items[_index])
            PropMenu._store.sortByIndex = _index
            filterPropItems()
            updateDividerItem()
            setPropItems()
        end

        return item
    end)
    
    if PropMenu._store.filtersShown == true then
        menu:AddItem(sortByItem)
    end


    -- Create the sort order filter item
    local sortOrderItem = getMenuItem(MENU_TERM, "sortOrderItem", function()
        local item = UIMenuListItem.New("Sort Order", PropMenu._store.sortOrderValues, PropMenu._store.sortOrderIndex, "Chose which direction the list is sorted in")

        item.OnListChanged = function(_menu, _item, _index)
            logger:debug("Switching sort order to: %s", _item.Items[_index])
            PropMenu._store.sortOrderIndex = _index
            filterPropItems()
            updateDividerItem()
            setPropItems()
        end

        return item
    end)
    
    if PropMenu._store.filtersShown == true then
        menu:AddItem(sortOrderItem)
    end


    -- Create the divider item
    menu:AddItem(getMenuItem(MENU_TERM, "dividerItem", function()
        local item = UIMenuSeparatorItem.New("", true)
        local propCount = #PropMenu._store.filteredPropItems
        local allowedSlots = 9 - (PropMenu._store.filtersShown == true and 6 or 3)
        local neededPages = math.max(math.ceil(propCount / allowedSlots), 1)

        item:Label(("%d Props (Page %d/%d)"):format(propCount, PropMenu._store.currentPropPage, neededPages))

        return item
    end))


    -- Filter and add the prop items for the page
    filterPropItems()
    updateDividerItem()
    setPropItems()


    -- Add custom scrolling logic
    menu.OnIndexChange = function(_menu, _newIndex)
        local preDividerSlots = PropMenu._store.filtersShown == true and 6 or 3

        -- Handle prop preview logic
        local isPropIndex = _newIndex > preDividerSlots
        if isPropIndex then
            local _item = _menu.Items[_newIndex]
            local _itemData = _item:ItemData()
            local _prop = Props[_itemData.propNum]
            local _propVariation = _prop.variants[_item._Index]

            logger:debug("Previewing hash from menu index change")
            PropMenu:preview(_propVariation.hash)
        else
            PropMenu:preview()
        end


        -- Handle custom scrolling logic
        local hasMultiplePages = PropMenu._store.maxPropPage > 1
        if not hasMultiplePages then
            PropMenu._store.lastSelectMenuIndex = _newIndex
            return
        end
        
        local isOnFirstPage = PropMenu._store.currentPropPage == 1
        local isOnLastPage = PropMenu._store.currentPropPage == PropMenu._store.maxPropPage

        local isPropIndex = _newIndex > preDividerSlots
        if isPropIndex then
            local _itemData = _menu.Items[_newIndex]:ItemData()
            local _prop = Props[_itemData.propNum]
            local _propVariation = _prop.variants[_newIndex]

            logger:debug("Previewing hash from menu index change")
            PropMenu:preview(_propVariation.hash)
        end

        if PropMenu._store.lastSelectMenuIndex > preDividerSlots and _newIndex == 1 and not isOnLastPage then
            logger:debug("Increasing page from %d to %d (new index = %d)", PropMenu._store.currentPropPage, PropMenu._store.currentPropPage + 1, _newIndex)
            setPropItems(PropMenu._store.currentPropPage + 1)
            updateDividerItem()
            _menu:CurrentSelection(preDividerSlots + 1)
        elseif _newIndex == (preDividerSlots - 1) and not isOnFirstPage then
            logger:debug("Decreasing page from %d to %d (new index = %d)", PropMenu._store.currentPropPage, PropMenu._store.currentPropPage - 1, _newIndex)
            setPropItems(PropMenu._store.currentPropPage - 1)
            updateDividerItem()
            _menu:CurrentSelection(#_menu.Items)
        end

        PropMenu._store.lastSelectMenuIndex = _newIndex
        return
    end


    -- Handle deleting the preview
    menu.OnMenuClose = function(_menu)
        PropMenu:preview()
    end

    return menu
end

local function buildSettingsMenu()
    local menu = newUIMenu("Settings")
	local dummyItem = UIMenuItem.New("dummyItem", "dummyItem")
	menu:AddItem(dummyItem)

    return menu
end

local function buildMainMenu()
    local MENU_TERM = "mainMenu"
    local menu = newUIMenu("Main Menu")

	
    menu:AddItem(getMenuItem(MENU_TERM, "favouritesMenuItem", function()
        local item = UIMenuItem.New("Favourite Props", "Opens the list of favorited props")
        item:RightLabel(">>>")

        item.Activated = function(_menu, _item)
            _menu:SwitchTo(PropMenu:getMenu("favouritesMenu"))
        end

        return item
    end))

	
    menu:AddItem(getMenuItem(MENU_TERM, "recentsMenuItem", function()
        local item = UIMenuItem.New("Recent Props", "Opens the list of recently used props")
        item:RightLabel(">>>")

        item.Activated = function(_menu, _item)
            _menu:SwitchTo(PropMenu:getMenu("recentsMenu"))
        end

        return item
    end))

	
    menu:AddItem(getMenuItem(MENU_TERM, "selectMenuItem", function()
        local item = UIMenuItem.New("Select Prop", "Opens the list of props to spawn")
        item:RightLabel(">>>")

        item.Activated = function(_menu, _item)
            _menu:SwitchTo(PropMenu:getMenu("selectMenu"))
        end

        return item
    end))

	
    menu:AddItem(getMenuItem(MENU_TERM, "settingsMenuItem", function()
        local item = UIMenuItem.New("Settings", "Opens the settings menu")
        item:RightLabel(">>>")

        item.Activated = function(_menu, _item)
            _menu:SwitchTo(PropMenu:getMenu("settingsMenu"))
        end

        return item
    end))


    return menu
end

local function buildPropCategoriesFilterMenu()
    local MENU_TERM = "propCategoriesFilterMenu"
    local menu = newUIMenu("Prop Categories")
    

    -- Set storage variables
    PropMenu._store.propCategories = {}


    -- Pre fill the categories table
    for _, prop in ipairs(Props) do
        logger:debug(("Adding flags from prop '%s'"):format(prop.name))
        for __, flag in ipairs(prop.flags) do
            logger:debug(("Adding flag '%s'"):format(flag))
            PropMenu._store.propCategories[flag] = true
        end
    end

	
    -- Create the category items
    for flag, _ in pairs(PropMenu._store.propCategories) do
        menu:AddItem(getMenuItem(MENU_TERM, ("categoryItem:%s"):format(flag), function()
            local item = UIMenuCheckboxItem.New(flag, PropMenu._store.propCategories[flag], 1)

            item.OnCheckboxChanged = function(_menu, _item, _checked)
                PropMenu._store.propCategories[flag] = _checked
            end
    
            return item
        end))
    end


    menu.OnMenuClose = function(_menu)
        PropMenu._store.filterPropItems()
        PropMenu._store.updateDividerItem()
        PropMenu._store.setPropItems()
    end

    return menu
end

local function buildMenu(menu)
    logger:debug("Building menu for key '%s'", menu)
    local menuTerm = toMenuTerm(menu)

    if menuTerm == "favouritesMenu" then
        return buildFavouritesMenu()
    elseif menuTerm == "recentsMenu" then
        return buildRecentsMenu()
    elseif menuTerm == "selectMenu" then
        return buildSelectMenu()
    elseif menuTerm == "settingsMenu" then
        return buildSettingsMenu()
    elseif menuTerm == "mainMenu" then
        return buildMainMenu()
    elseif menuTerm == "propCategoriesFilterMenu" then
        return buildPropCategoriesFilterMenu()
    end

    return nil
end

-- OPTIONS: forceRebuild, noBuild
--[[
    ** = Hidden or shown depending on another button
    *** = Dynamic Item(s)

    MainMenu
        - Favourite Props
        - Recent Props
        - Select Prop
            - Search
            - Show/Hide Filters
            - ** Prop Categories
                - *** List of prop categories w/ checkboxes
            - ** Sort By (Name | Number | Total Variants)
            - ** Sort Order (Ascending | Desending)
            - [DIVIDER]
            - *** Filtered Props
        - Settings
            - Prop Placement Opacity
]]
function PropMenu:getMenu(menu, options)
    options = options or {}
    logger:debug("Trying to fetch menu for key '%s' with options: %s", menu, json.encode(options))

    -- Convert the menu string to the menu variable term
    local menuTerm = toMenuTerm(menu)


    -- If we are completley skipping any build stage, return a nullable value
    if options.noBuild == true then
        return self._menuStore[menuTerm]
    end


    -- If we are forcing a rebuild of the menu, or there is none already build, build the specified menu
    if options.forceRebuild == true or self._menuStore[menuTerm] == nil then
        self._menuStore[menuTerm] = buildMenu(menuTerm)
    end


    return self._menuStore[menuTerm]
end

function PropMenu:open()
    -- Check if a menu is already open
    if MenuHandler:IsAnyMenuOpen() then
        print("Menu already open")
        return
    end

    -- Open the main menu
    self:getMenu("mainMenu"):Visible(true)
end

function PropMenu:close()
    -- Check if there is no menu open
    if not MenuHandler:IsAnyMenuOpen() then
        return
    end

    -- Close the current menu
    MenuHandler:CloseAndClearHistory()
end

function PropMenu:toggle()
    if MenuHandler:IsAnyMenuOpen() then
        self:close()
    else
        self:open()
    end
end

function PropMenu:preview(model)
    -- Handle stopping preview    
    if model == nil then
        if PropMenu._preview.handle ~= nil and DoesEntityExist(PropMenu._preview.handle) then
            DeleteEntity(PropMenu._preview.handle)

            PropMenu._preview.handle = nil
            PropMenu._preview.modelHash = nil
        end

        for handle, _ in pairs(PropMenu._preview.deadHandles) do
            if DoesEntityExist(handle) then
                DeleteEntity(handle)
            else
                PropMenu._preview.deadHandles[handle] = nil
            end
        end

        return
    end

    -- Get the hash for the model
    local modelHash = type(model) == "string" and getHash(model) or model
    
    -- Check if we are currently previewing a different prop
    if PropMenu._preview.modelHash ~= nil and modelHash ~= PropMenu._preview.modelHash then
        self:preview()
    elseif PropMenu._preview.modelHash ~= nil and modelHash == PropMenu._preview.modelHash then
        return
    end

    Citizen.CreateThread(function()
        local ped = PlayerPedId()
        local position = GetEntityCoords(ped)
        local fwdVector = GetEntityForwardVector(ped)
        local propPosition = position + fwdVector * 3

        PropMenu._preview.modelHash = modelHash
        loadModel(modelHash)
        if PropMenu._preview.handle ~= nil then
            PropMenu._preview.deadHandles[PropMenu._preview.handle] = PropMenu._preview.handle
        end
        PropMenu._preview.handle = CreateObject(modelHash, propPosition.x, propPosition.y, propPosition.z, false, false, false)
        unloadModel(modelHash)

        SetEntityAlpha(PropMenu._preview.handle, 210)
        SetEntityCollision(PropMenu._preview.handle, false, false)

        while PropMenu._preview.handle ~= nil and DoesEntityExist(PropMenu._preview.handle) do
            Citizen.Wait(0)
            position = GetEntityCoords(ped)
            fwdVector = GetEntityForwardVector(ped)
            propPosition = position + fwdVector * 3
            
            SetEntityCoords(PropMenu._preview.handle, propPosition.x, propPosition.y, propPosition.z, false, false, false, false)
            PlaceObjectOnGroundProperly_2(PropMenu._preview.handle)
            
            local rotationSpeed = 0.1
            local propRot = GetEntityRotation(PropMenu._preview.handle, 2)
            if propRot.z + rotationSpeed >= 180 then
                propRot = vector3(propRot.x, propRot.y, -180.0 + (propRot.z + rotationSpeed - 180))
            else
                propRot = vector3(propRot.x, propRot.y, propRot.z + rotationSpeed)
            end

            SetEntityRotation(PropMenu._preview.handle, propRot.x, propRot.y, propRot.z, 2, false)

            for handle, _ in pairs(PropMenu._preview.deadHandles) do
                if DoesEntityExist(handle) then
                    DeleteEntity(handle)
                else
                    PropMenu._preview.deadHandles[handle] = nil
                end
            end
        end

    end)
end