local _rawset = rawset

-- Function localization
local type = type
local pairs = pairs
local tostring = tostring
local table_sort = table.sort
local table_type = table.type
local table_insert = table.insert


---------------------------------
--- ox_lib EXTENSIONS | START ---
---------------------------------

---Checks if tbl contains the given values. Only intended for simple values and unnested tables.
---@param tbl table
---@param value any
---@return boolean
---@author ox_lib (https://github.com/overextended/ox_lib/blob/master/imports/table/shared.lua)
local function table_contains(tbl, value)
	if type(value) ~= "table" then
		for _, v in pairs(tbl) do
			if v == value then return true end
		end
	else
		local matched_values = 0
		local values = 0
		for _, v1 in pairs(value) do
			values += 1

			for _, v2 in pairs(tbl) do
				if v1 == v2 then matched_values += 1 end
			end
		end
		if matched_values == values then return true end
	end

	return false
end


---Compares if two values are equal, iterating over tables and matching both keys and values.
---@param t1 any
---@param t2 any
---@return boolean
---@author ox_lib (https://github.com/overextended/ox_lib/blob/master/imports/table/shared.lua)
local function table_matches(t1, t2)
	local type1, type2 = type(t1), type(t2)

	if type1 ~= type2 then return false end
	if type1 ~= "table" and type2 ~= "table" then return t1 == t2 end

	for k1,v1 in pairs(t1) do
	   local v2 = t2[k1]
	   if v2 == nil or not table_matches(v1,v2) then return false end
	end

	for k2,v2 in pairs(t2) do
	   local v1 = t1[k2]
	   if v1 == nil or not table_matches(v1,v2) then return false end
	end

	return true
end


---Recursively clones a table to ensure no table references.
---@generic T
---@param tbl T
---@return T
---@author ox_lib (https://github.com/overextended/ox_lib/blob/master/imports/table/shared.lua)
local function table_deepclone(tbl)
	tbl = table.clone(tbl)

	for k, v in pairs(tbl) do
		if type(v) == "table" then
			tbl[k] = table_deepclone(v)
		end
	end

	return tbl
end


---Merges two tables together. Defaults to adding duplicate keys together if they are numbers, otherwise they are overriden.
---@param t1 table
---@param t2 table
---@param addDuplicateNumbers boolean? add duplicate number keys together if true, replace if false. Defaults to true.
---@return table
---@author ox_lib (https://github.com/overextended/ox_lib/blob/master/imports/table/shared.lua)
local function table_merge(t1, t2, addDuplicateNumbers)
    if addDuplicateNumbers == nil then addDuplicateNumbers = true end
    for k, v in pairs(t2) do
        local type1 = type(t1[k])
        local type2 = type(v)

		if type1 == "table" and type2 == "table" then
            table_merge(t1[k], v, addDuplicateNumbers)
        elseif addDuplicateNumbers and (type1 == "number" and type2 == "number") then
            t1[k] += v
		else
			t1[k] = v
        end
    end

    return t1
end


---Return true if `tbl` is set as read-only.
---@param tbl table
---@return boolean
---@author ox_lib (https://github.com/overextended/ox_lib/blob/master/imports/table/shared.lua)
local function table_isfrozen(tbl)
    return getmetatable(tbl) == "readonly"
end


---@author ox_lib (https://github.com/overextended/ox_lib/blob/master/imports/table/shared.lua)
local function frozenNewIndex(self)
    error(("cannot set values on a frozen table (%s)"):format(self), 2)
end


---@param tbl table
---@param index any
---@param value any
---@return table
---@author ox_lib (https://github.com/overextended/ox_lib/blob/master/imports/table/shared.lua)
function rawset(tbl, index, value)
    if table_isfrozen(tbl) then
        frozenNewIndex(tbl)
    end

    return _rawset(tbl, index, value)
end


---Makes a table read-only, preventing further modification. Unfrozen tables stored within `tbl` are still mutable.
---@generic T : table
---@param tbl T
---@return T
---@author ox_lib (https://github.com/overextended/ox_lib/blob/master/imports/table/shared.lua)
local function table_freeze(tbl)
    local copy = table.clone(tbl)
    local metatbl = getmetatable(tbl)

    table.wipe(tbl)
    setmetatable(tbl, {
        __index = metatbl and setmetatable(copy, metatbl) or copy,
        __metatable = "readonly",
        __newindex = frozenNewIndex,
        __len = function() return #copy end,
        ---@diagnostic disable-next-line: redundant-return-value
        __pairs = function() return next, copy end,
    })

    return tbl
end


table.contains = table_contains
table.matches = table_matches
table.deepclone = table_deepclone
table.merge = table_merge
table.freeze = table_freeze
table.isFrozen = table_isfrozen
-------------------------------
--- ox_lib EXTENSIONS | END ---
-------------------------------



-----------------------------------
--- DevJacob EXTENSIONS | START ---
-----------------------------------
---@param self table
---@author Jacob Paulin (DevJacob)
local function table_isArray(self, excludeEmptyArr)
    if type(self) ~= "table" then
        return false
    end

    if table_type ~= nil then
        return table_type(self) == "array"
    else
        -- Collect the total number of keys and store the keys that are of type number
        local totalKeys = 0
        local keySum = 0
        local numberKeys = {}
        for key, _ in pairs(self) do
            totalKeys = totalKeys + 1
            if type(key) == "number" then
                table_insert(numberKeys, key)
                keySum = keySum + key
            end
        end

        -- If the size of the numbered keys and total keys mis-match, we have a table/object
        if totalKeys ~= #numberKeys then
            return false
        end

        -- If the sizes match, ensure that the keys are ordered
        if SHARED_TBL.math.additiveFactorial(#numberKeys) - 1 ~= keySum then
            return false
        end

        -- Handle exclusion of empty arrays
        if excludeEmptyArr == true and totalKeys == 0 then
            return false
        end
        
        return true
    end
end

---@param self table
---@param value any
---@return boolean isInTable
---@author Jacob Paulin (DevJacob)
local function table_hasValue(self, value)
    for _, val in pairs(self) do
        if val == value then
            return true
        end
    end

    return false
end


---@param self table
---@param key any
---@return boolean isInTable
---@author Jacob Paulin (DevJacob)
local function table_hasKey(self, key)
    return self[key] ~= nil
end


---@param self table
---@param keepValOrFunc any|(fun(array: table, index: number, nextIndex: number): boolean))
---@return table result
---@author Jacob Paulin (DevJacob)
local function table_removeValue(self, keepValOrFunc)
    local useFunc = type(keepValOrFunc) == "function"
    local nextIndex, size = 1, #self;

    for index = 1, size do
        if useFunc == true and keepValOrFunc(self, index, nextIndex) or self[index] ~= keepValOrFunc then
            -- Move index's kept value to nextIndex's position, if it's not already there.
            if index ~= nextIndex then
                self[nextIndex] = self[index];
                self[index] = nil;
            end
            nextIndex = nextIndex + 1; -- Increment position of where we'll place the next kept value.
        else
            self[index] = nil;
        end
    end

    return self;
end


---@param self table
---@param tbl table
---@param keepOrigOnConflict boolean
---@return table table
---@author Jacob Paulin (DevJacob)
local function table_combine(self, tbl, keepOrigOnConflict)
    local tableTypes = table_type ~= nil
        and { orig = table_type(self), new = table_type(tbl) }
        or { orig = table_isArray(self), new = table_isArray(tbl) }

    if tableTypes.orig ~= tableTypes.new then
        error(("Table types '%s' and '%s' are not compatible with eachother!"):format(tableTypes.orig, tableTypes.new))
    end

    local isArray = tableTypes.orig == (table_type ~= nil and "array" or true)
    for key, value in pairs(tbl) do
        if isArray then
            table.insert(self, value)
        elseif not (table_hasKey(self, key) and keepOrigOnConflict == true) then
            self[key] = type(value) == "table"
                and table_combine(self[key], value, keepOrigOnConflict)
                or value
        end

        ::continue::
    end

    return self
end


---@param self table
---@author Jacob Paulin (DevJacob)
local function table_toString(self, options, _indent)
    options = options or {}
    if options.printFuncAsString == nil then options.printFuncAsString = false end
    if options.printBoolAsString == nil then options.printBoolAsString = false end
    if options.printNilAsString == nil then options.printNilAsString = false end
    if options.subNilForNull == nil then options.subNilForNull = false end
    if options.omitTrailingComma == nil then options.omitTrailingComma = false end
    if options.useColons == nil then options.useColons = false end

    _indent = _indent or 0

    local components = {
        ["number"] = {
            ["number"] = {},
            ["string"] = {},
            ["boolean"] = {},
            ["function"] = {},
            ["nil"] = {},
            ["table"] = {},
            ["vector2"] = {}, -- FiveM Specific Type
            ["vector3"] = {}, -- FiveM Specific Type
            ["vector4"] = {}, -- FiveM Specific Type
        },
        ["string"] = {
            ["number"] = {},
            ["string"] = {},
            ["boolean"] = {},
            ["function"] = {},
            ["nil"] = {},
            ["table"] = {},
            ["vector2"] = {}, -- FiveM Specific Type
            ["vector3"] = {}, -- FiveM Specific Type
            ["vector4"] = {}, -- FiveM Specific Type
        },
    }

    for key, value in pairs(self) do
        local keyType = type(key)
        if components[keyType] == nil then
            goto continue
        end

        local valueType = type(value)
        local currentLength = #components[keyType][valueType]

        components[keyType][valueType][currentLength + 1] = {
            key = key,
            value = value,
        }

        ::continue::
    end

    local sortFunc = function(a, b)
        return a.key < b.key
    end

    table_sort(components["number"]["number"], sortFunc)
    table_sort(components["number"]["string"], sortFunc)
    table_sort(components["number"]["boolean"], sortFunc)
    table_sort(components["number"]["function"], sortFunc)
    table_sort(components["number"]["nil"], sortFunc)
    table_sort(components["number"]["table"], sortFunc)
    table_sort(components["number"]["vector2"], sortFunc) -- FiveM Specific Type
    table_sort(components["number"]["vector3"], sortFunc) -- FiveM Specific Type
    table_sort(components["number"]["vector4"], sortFunc) -- FiveM Specific Type
    

    table_sort(components["string"]["number"], sortFunc)
    table_sort(components["string"]["string"], sortFunc)
    table_sort(components["string"]["boolean"], sortFunc)
    table_sort(components["string"]["function"], sortFunc)
    table_sort(components["string"]["nil"], sortFunc)
    table_sort(components["string"]["table"], sortFunc)
    table_sort(components["string"]["vector2"], sortFunc) -- FiveM Specific Type
    table_sort(components["string"]["vector3"], sortFunc) -- FiveM Specific Type
    table_sort(components["string"]["vector4"], sortFunc) -- FiveM Specific Type

    local specialTable = {}
    local function specialTable_add(value)
        specialTable[#specialTable + 1] = value
    end
    
    specialTable_add(components["number"]["number"])
    specialTable_add(components["number"]["string"])
    specialTable_add(components["number"]["boolean"])
    specialTable_add(components["number"]["function"])
    specialTable_add(components["number"]["vector2"]) -- FiveM Specific Type
    specialTable_add(components["number"]["vector3"]) -- FiveM Specific Type
    specialTable_add(components["number"]["vector4"]) -- FiveM Specific Type
    specialTable_add(components["number"]["nil"])

    specialTable_add(components["string"]["number"])
    specialTable_add(components["string"]["string"])
    specialTable_add(components["string"]["boolean"])
    specialTable_add(components["string"]["function"])
    specialTable_add(components["string"]["vector2"]) -- FiveM Specific Type
    specialTable_add(components["string"]["vector3"]) -- FiveM Specific Type
    specialTable_add(components["string"]["vector4"]) -- FiveM Specific Type
    specialTable_add(components["string"]["nil"])

    -- Always sort tables last
    specialTable_add(components["number"]["table"])
    specialTable_add(components["string"]["table"])

    local definer = options.useColons == true and ": " or " = "
    local str = "{\r\n"
    _indent = _indent + 2
    for _1, items in ipairs(specialTable) do
        for itemIndex, item in ipairs(items) do
            local key = item.key
            local keyType = type(key)
            local value = item.value
            local valueType = type(value)

            str = str .. string.rep(" ", _indent)
        
            if (keyType == "number") then
                str = str .. "[" .. key .. "]" .. definer
            elseif (keyType == "string") then
                str = str .. key .. definer  
            end
        
            local lineEnd = (options.omitTrailingComma == true and itemIndex == #items) and "\r\n" or ",\r\n"
            if valueType == "number" then
                str = str .. value .. lineEnd
            
            elseif valueType == "string" then
                str = str .. "\"" .. value .. "\"" .. lineEnd
            
            elseif valueType == "table" then
                if value == self then
                    str = str .. "{ Circular... }" .. lineEnd
                else
                    str = str .. table_toString(value, options, _indent) .. lineEnd
                end
            
            elseif valueType == "boolean" then
                if options.printBoolAsString == true then
                    str = str .. "\"" .. tostring(value) .. "\"" .. lineEnd
                else
                    str = str .. tostring(value) .. lineEnd
                end

            elseif valueType == "function" then
                if options.printFuncAsString == true then
                    str = str .. "\"" .. tostring(value) .. "\"" .. lineEnd
                else
                    str = str .. tostring(value) .. lineEnd
                end

            elseif valueType == "nil" then
                local _val = options.subNilForNull == true and "null" or "nil"
                if options.printNilAsString == true then
                    str = str .. "\"" .. _val .. "\"" .. lineEnd
                else
                    str = str .. _val .. lineEnd
                end

            else
                str = str .. "\"" .. tostring(value) .. "\"" .. lineEnd
            end
        end
    end

    str = str .. string.rep(" ", _indent - 2) .. "}"
    return str
end

table.isArray = table_isArray
table.hasValue = table_hasValue
table.hasKey = table_hasKey
table.removeValue = table_removeValue
table.combine = table_combine
table.toString = table_toString
---------------------------------
--- DevJacob EXTENSIONS | END ---
---------------------------------