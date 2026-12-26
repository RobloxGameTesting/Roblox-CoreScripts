local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)
local Enums = require(EditProfile.Common.Enums)
local EditDisplayName = require(EditProfile.Components.EditDisplayName)
local EditBio = require(EditProfile.Components.EditBio)
local TextKeys = require(EditProfile.Common.TextKeys)
local FFlagEditProfileAlignBioTranslationKeys = require(EditProfile.Flags.FFlagEditProfileAlignBioTranslationKeys)
local useRealNamesInDisplayNamesEnabled = require(EditProfile.Hooks.useRealNamesInDisplayNamesEnabled)
local Navigation = require(parent.Navigation)
local useNavigation = Navigation.useNavigation
local Promise = require(parent.Promise)
local ProfilePlatformCommon = require(parent.ProfilePlatformCommon)
local ProfileRefreshSignal = ProfilePlatformCommon.Signals.ProfileRefreshSignal

local dict = {
	[Enums.Screens.EditDisplayName] = {
		component = EditDisplayName,
		titleKey = TextKeys.EditDisplayName,
	},
	[Enums.Screens.EditBio] = {
		component = EditBio,
		titleKey = if FFlagEditProfileAlignBioTranslationKeys then TextKeys.EditBio else TextKeys.About,
	},
}

return function(key)
	local entry = dict[key]
	local navigation = useNavigation()
	local realNamesInDisplayNamesEnabled = useRealNamesInDisplayNamesEnabled()

	local ref = React.useRef(nil)
	local isLoading, setIsLoading = React.useState(false)
	local hasError, setHasError = React.useState(false)

	local updateErrorState = React.useCallback(function(flag: boolean)
		setHasError(flag)
	end, {})

	local onClose = React.useCallback(function()
		ProfileRefreshSignal.notifyProfileRefresh()
		navigation.goBack()
	end, { navigation })

	local registerSaveHandler = React.useCallback(function(current)
		ref.current = current
	end, {})

	local onSave = React.useCallback(function()
		if ref.current and not hasError then
			setIsLoading(true)
			Promise.resolve(ref.current())
				:andThen(function()
					setIsLoading(false)
					onClose()
				end)
				:catch(function(_)
					setIsLoading(false)
				end)
		end
	end, { hasError })

	local titleKey
	if key == Enums.Screens.EditDisplayName then
		titleKey = if realNamesInDisplayNamesEnabled then TextKeys.EditAgedUpDisplayName else TextKeys.EditDisplayName
	else
		titleKey = entry.titleKey
	end

	return {
		component = entry.component,
		titleKey = titleKey,
		saveKey = TextKeys.SaveButtonText,
		onClose = onClose,
		onSave = onSave,
		isLoading = isLoading,
		registerSaveHandler = registerSaveHandler,
		updateErrorState = updateErrorState,
		hasError = hasError,
	}
end