MenuType = {}
MenuType.MAIN = 1
MenuType.FAVOURITES = 2
MenuType.RECENTS = 3
MenuType.SELECT = 4
MenuType.SETTINGS = 5
MenuType.PROP_CATEGORIES_FILTER = 6


local _MenuController = {}
_MenuController.menuStore = {}
_MenuController.itemStore = {}

for _, val in pairs(MenuType) do
    _MenuController.menuStore[val] = nil
    _MenuController.itemStore[val] = {}
end


MenuController = setmetatable(_MenuController, MenuController)
MenuController.__index = MenuController
MenuController.__call = function()
    return "MenuController"
end


function MenuController:getMenu(menuType, options)
    logger:trace("MenuController:getMenu(%d, ...)", menuType)
    
    options = options or {}
    local noBuild = options["noBuild"] or false
    local forceRebuild = options["forceRebuild"] or false

    if noBuild then
        return self.menuStore[menuType]
    end

    if forceRebuild or nil == self.menuStore[menuType] then
        self.menuStore[menuType] = self:buildMenu(menuType)
    end

    return self.menuStore[menuType]
end


function MenuController:getItem(menuType, storeKey, createFunc)
    logger:trace("MenuController:getItem(%d, \"%s\", %s)", menuType, storeKey, tostring(createFunc))

    if nil == self.itemStore[menuType][storeKey] then
        self.itemStore[menuType][storeKey] = createFunc()
    end

    return self.itemStore[menuType][storeKey]
end


function MenuController:buildMenu(menuType)
    logger:trace("MenuController:buildMenu(%d)", menuType)

    if MenuType.MAIN == menuType then
        return buildMainMenu()
    end

    if MenuType.FAVOURITES == menuType then
        return buildFavouritesMenu()
    end

    if MenuType.RECENTS == menuType then
        return buildRecentsMenu()
    end

    if MenuType.SELECT == menuType then
        return buildSelectMenu()
    end

    if MenuType.SETTINGS == menuType then
        return buildSettingsMenu()
    end

    if MenuType.PROP_CATEGORIES_FILTER == menuType then
        return buildPropCategoriesFilterMenu()
    end

    return nil
end


function MenuController:newUIMenu(menuName)
    logger:trace("MenuController:newUIMenu(\"%s\")", menuName)

    local menu = UIMenu.New(
        "Prop Tools",
        menuName,
        15,
        15,
        false,
        "commonmenu",
        "interaction_bgd",
        false
    )

    menu:MaxItemsOnScreen(9)
    menu:AnimationEnabled(false)
    menu:Enabled3DAnimations(false)
    menu:AnimationType(MenuAnimationType.LINEAR)
	menu:BuildingAnimation(MenuBuildingAnimation.NONE)
	menu:ScrollingType(MenuScrollingType.CLASSIC)
    menu:MouseSettings(false, true, true, false, true)

    return menu
end


function MenuController:open()
    -- Check if a menu is already open
    if MenuHandler:IsAnyMenuOpen() then
        logger:debug("Menu already open")
        return
    end

    -- Open the main menu
    self:getMenu(MenuType.MAIN):Visible(true)
end


function MenuController:close()
    -- Check if there is no menu open
    if not MenuHandler:IsAnyMenuOpen() then
        logger:debug("No menu open")
        return
    end

    -- Close the current menu
    MenuHandler:CloseAndClearHistory()
end


function MenuController:toggle()
    if MenuHandler:IsAnyMenuOpen() then
        self:close()
    else
        self:open()
    end
end