local function checkName(name, name2): boolean -- 2 equivalent calls inferred from this helper
	if type(name) == "table" then
		for _, v in pairs(name) do
			if v == name2 then
				return true
			end
		end
	elseif type(name) == "string" then
		return name == name2
	end
	return false
end

local function getReadableName(name) -- 2 equivalent calls inferred from this helper
	if type(name) == "table" then
		return table.concat(name, " or ")
	elseif type(name) == "string" then
		return name
	end
	return "*"
end

local function validateWithSchemaHelper(instance, instance2, dict)
	if
		instance2.ClassName ~= instance.ClassName
		or instance.Name ~= nil and not checkName(instance.Name, instance2.Name) -- inferred equivalent call
	then
		return { success = false }
	end
	if instance._ignoreDescendants then
		assert(
			not instance._children,
			"if _ignoreDescendants is true, there should be no descendants in the schema as they would be ignored anyway"
		)

		for _, descendant in instance2:GetDescendants() do
			dict[descendant] = true
		end

		dict[instance2] = true
		return { success = true }
	elseif instance._children then
		for _, child in pairs(instance._children) do
			local found = false
			local v
			for _, child2 in pairs(instance2:GetChildren()) do
				if dict[child2] then
					continue
				end

				local result = validateWithSchemaHelper(child, child2, dict)
				if result.success then
					found = true
					break
				elseif result.message then
					v = result
				end
			end
			if not found and not child._optional then
				if v then
					return v
				end
				return {
					success = false,
					message = "Could not find a " .. child.ClassName .. " called " .. getReadableName(child.Name) -- inferred equivalent call
						.. " inside " .. instance2.Name,
				}
			end
		end
	end

	dict[instance2] = true

	return { success = true }
end
local function validateWithSchema(instance, instance2, _)
	if
		instance2.ClassName ~= instance.ClassName
		or instance.Name ~= nil and not checkName(instance.Name, instance2.Name) -- inferred equivalent call
	then
		return {
			success = false,
			message = "Expected top-level instance to be a " .. instance.ClassName .. " named "
				.. getReadableName(instance.Name), -- inferred equivalent call
		}
	end

	local byDescendant = {}
	local result = validateWithSchemaHelper(instance, instance2, byDescendant)

	if not result.success then
		return { success = false, message = "" }
	end
	local fullNames = {}
	for _, descendant in pairs(instance2:GetDescendants()) do
		if byDescendant[descendant] == nil then
			fullNames[#fullNames + 1] = descendant:GetFullName()
		end
	end

	if #fullNames > 0 then
		return { success = false, message = "" }
	end

	return { success = true }
end
return validateWithSchema