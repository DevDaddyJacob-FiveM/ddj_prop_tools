Props = {}

local _propNames = {}
local nextPropIndex = 1

function addProps(...)
    local newProps = { ... }
    logger:debug("Adding %d prop(s) to the list", #newProps)

    local newPropsAdded = false
    for key, value in pairs(newProps) do
        local name = value.name or "nil"

        -- Check if a prop with this name has already been added
        if nil ~= _propNames[name] then
            logger:error(
                "Cannot add prop with name '%s' and x%d variant(s) to the prop list because the "
                    .. "name is already used!",
                name,
                #(value.variants or {})
            )
            goto continue
        end

        logger:debug(
            "Added prop named '%s' with x%d variant(s) as number %d",
            name,
            #(value.variants or {}),
            nextPropIndex
        )
        
        Props[nextPropIndex] = value
        _propNames[name] = true
        nextPropIndex = nextPropIndex + 1
        newPropsAdded = true

        ::continue::
    end

    if newPropsAdded then
        validateProps()
    end
end

function validateProps()
    local _props = Props
    local _validProps = {}

    -- Make sure the list exists
    if nil == _props then
        logger:error("The prop list in the props.lua file could not be found!")
        return
    end

    local propSchema = {
        name = "string",
        flags = "string[]",
        variants = "table[]"
    }
    
    local variantSchema = {
        name = "string",
        model = "string",
        hash = "number",
        texture = "number?"
    }
    
    logger:info("Validating props list...")
    for index, prop in ipairs(_props) do
        logger:debug("Validating prop #%s...", index)
        local cleanProp = {}

        -- Check the prop structure
        for key, keyType in pairs(propSchema) do
            logger:trace("[Prop #%s] Checking for key '%s'", index, key)

            if not Types.check(keyType, prop[key]) then
                logger:warn(
                    "Prop #%s is misconfigured, key '%s' must be of type '%s'!",
                    index,
                    key,
                    keyType
                )

                cleanProp = nil

                break
            end

            cleanProp[key] = prop[key]
        end

        -- Check if there are missing keys
        if nil == cleanProp then
            logger:warn(
                "Prop #%s is misconfigured, and has been removed from the prop list",
                index
            )
            goto continue
        end

        -- Check the variant structure
        local cleanVariantList = {}
        for variantIndex, variant in pairs(cleanProp.variants) do
            local cleanVariant = {}
            
            for key, keyType in pairs(variantSchema) do
                logger:trace(
                    "[Prop #%s Variant #%s] Checking for key '%s'",
                    index,
                    variantIndex,
                    key
                )

                if not Types.check(keyType, variant[key]) then
                    logger:warn(
                        "Prop #%s variant #%s is misconfigured, key '%s' must be of type '%s'!",
                        index,
                        variantIndex,
                        key,
                        keyType
                    )

                    cleanVariant = nil

                    break
                end

                cleanVariant[#cleanVariant + 1] = variant[key]
            end

            -- Check if there are missing keys
            if nil == cleanVariant then
                logger:warn(
                    "Prop #%s variant #%s is misconfigured, and has been removed from the variant list",
                    index,
                    variantIndex
                )
                goto continue2
            end

            cleanVariantList[#cleanVariantList + 1] = cleanVariant

            ::continue2::
        end

        -- Check for at least 1 variant
        if nil == cleanVariantList or 1 > #cleanVariantList then
            logger:warn(
                "Prop #%s has no variants, and has been removed from the prop list",
                index
            )
            goto continue
        end

        _validProps[#_validProps + 1] = cleanProp

        ::continue::
    end

    logger:info("Finished validating props list!")
    Props = _validProps
end

rpc.register("DevJacob:PropTools:Server:GetProps", function(source, cb)
    cb(Props)
end)