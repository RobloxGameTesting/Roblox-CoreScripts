local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local FFlagExpChatIdentityDisplayColor = require(ChatUIPrimitives.Flags.FFlagExpChatIdentityDisplayColor)
local Types = require(script.Parent.Parent.Types)

local function useIdentityNameStyle(object)
	local default = Foundation.Hooks.useTokens().Color.Content.Default
	local result = React.useMemo(function()
		return object:map(function(value)
			if value and value.displayColor then
				return { Color3 = value.displayColor, Transparency = default.Transparency }
			end
			return default
		end)
	end, { object, default })
	return if FFlagExpChatIdentityDisplayColor then result else nil
end

return useIdentityNameStyle