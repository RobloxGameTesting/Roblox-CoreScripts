local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local React = require(parent.React)
local Dictionary = require(parent.llama).Dictionary

local function getConnect(context) -- 1 equivalent call inferred from this helper
	return function(callback)
		local function transformedMapper(object, props)
			return Dictionary.map(callback(props), function(p: string, _)
				local success, result = pcall(function()
					return object:TranslateGameText(game, p)
				end)

				if success then
					return result
				end
				return ""
			end)
		end

		return function(p)
			local extended = React.Component:extend("Connected-" .. tostring(p))

			function extended:render()
				return React.createElement(context.Consumer, {
					render = function(object)
						return React.createElement(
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

return function(p)
	local context = React.createContext(p)

	return {
		Consumer = context.Consumer,
		Provider = context.Provider,
		connect = getConnect(context), -- inferred equivalent call
	}
end