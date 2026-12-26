local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Sizing = require(script.Parent.Parent.Parent.Sizing)
local getBubbleTone = require(script.Parent.getBubbleTone)

local context = React.createContext(nil)

local function createBubbleStyle(flag: boolean, tokens) -- 1 equivalent call inferred from this helper
	return { textStyle = getBubbleTone(flag, tokens).textStyle }
end

local function useBubbleStyle()
	local context2 = React.useContext(context)
	local tokens = Foundation.Hooks.useTokens()
	local bubbleStyle = React.useMemo(function()
		return createBubbleStyle(false, tokens) -- inferred equivalent call
	end, { tokens })
	if context2 ~= nil then
		return context2
	end
	return bubbleStyle
end

local function useBubbleFontStyle()
	return useBubbleStyle(), Sizing.useSizing().bubble.fontStyle
end

return {
	Context = context,
	createBubbleStyle = createBubbleStyle,
	useBubbleStyle = useBubbleStyle,
	useBubbleFontStyle = useBubbleFontStyle,
}