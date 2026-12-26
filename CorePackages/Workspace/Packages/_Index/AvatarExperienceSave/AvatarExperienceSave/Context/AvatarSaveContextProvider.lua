local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")
local parent = AvatarExperienceSave.Parent

local React = require(parent.React)

local AvatarSaveContext = require(script.Parent.AvatarSaveContext)
local useAvatarSaveContextProviderValue = require(script.Parent.useAvatarSaveContextProviderValue)

local function AvatarSaveContextProvider(props)
	local avatarSaveContextProviderValue = useAvatarSaveContextProviderValue()
	return React.createElement(AvatarSaveContext.Provider, {
		value = avatarSaveContextProviderValue,
	}, props.children)
end

return AvatarSaveContextProvider