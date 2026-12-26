local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)

local context = React.createContext(false)

local function useIsTranslationSettingEnabled()
	return React.useContext(context)
end

return {
	Context = context,
	useIsTranslationSettingEnabled = useIsTranslationSettingEnabled,
}