function buildPropCategoriesFilterMenu()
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