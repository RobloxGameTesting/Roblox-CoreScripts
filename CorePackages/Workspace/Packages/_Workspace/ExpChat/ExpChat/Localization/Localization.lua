local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Roact = require(parent.Roact)
local React = require(parent.React)
local Dictionary = require(parent.llama).Dictionary

local function mapStringToBeLocalized(object, value)
	if type(value) == "table" then
		local success, result = pcall(function()
			return object:FormatByKey(value[1], value[2])
		end)

		if success then
			return result
		end
		return ""
	end
	if type(value) == "string" then
		local success, result = pcall(function()
			return object:FormatByKey(value)
		end)

		if success then
			return result
		end
		return ""
	end

	return ""
end

local function getConnect(context) -- 1 equivalent call inferred from this helper
	return function(callback)
		local function transformedMapper(object, props)
			return Dictionary.map(callback(props), function(value, _)
				return mapStringToBeLocalized(object, value)
			end)
		end

		return function(p)
			local extended = Roact.Component:extend("Connected-" .. tostring(p))

			function extended:render()
				return Roact.createElement(context.Consumer, {
					render = function(object)
						return Roact.createElement(
							p,
							Dictionary.join(self.props, transformedMapper(object, self.props))
						)
					end,
				})
			end

			return extended
		end
	end
end

local function getUseLocalization(context) -- 1 equivalent call inferred from this helper
	return function(p)
		local context2 = React.useContext(context)
		return Dictionary.map(p, function(value, _)
			return mapStringToBeLocalized(context2, value)
		end)
	end
end

return function(p)
	local context = Roact.createContext(p)

	return {
		Consumer = context.Consumer,
		Provider = context.Provider,
		connect = getConnect(context), -- inferred equivalent call
		useLocalization = getUseLocalization(context), -- inferred equivalent call
	}
end