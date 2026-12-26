local asFocusable = require(script.Parent.asFocusable)

local function checkHostProperties(className)
	local instance = Instance.new(className)

	assert(instance:IsA("GuiObject"))
end

local function isValidFocusable(key) -- 1 equivalent call inferred from this helper
	local typeName = typeof(key)
	if typeName == "string" then
		local success = pcall(checkHostProperties, key)
		return success
	elseif typeName == "function" or typeName == "table" then
		return true
	end

	return false
end

local function createFocusableCache()
	local self = {}

	setmetatable(self, {
		__index = function(_, key)
			if not isValidFocusable(key) then -- inferred equivalent call
				error("Component " .. tostring(key) .. " (" .. typeof(key) .. ") is not a valid focusable component", 2)
			end

			local focusable = asFocusable(key)
			self[key] = focusable

			return focusable
		end,
		__tostring = function(self)
			local v = "{"
			for k, item in pairs(self) do
				v = ("%s\n\t%s -> %s"):format(v, tostring(k), tostring(item))
			end
			return v .. "\n}"
		end,
	})

	return self
end

return createFocusableCache