local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)

local fetchInternal = require(AvatarExperienceProfilePictureEditor.Api.fetchInternal)
local EditProfileImageAnalytics = require(AvatarExperienceProfilePictureEditor.Analytics.EditProfileImageAnalytics)
local profileFramesWidgetsApi = require(AvatarExperienceProfilePictureEditor.Api.profileFramesWidgetsApi)
local mapWidgetContentToFrameItems = require(AvatarExperienceProfilePictureEditor.Utils.mapWidgetContentToFrameItems)

local function useProfileFrames()
	local frameItems, setFrameItems = React.useState({})
	local isLoading, setIsLoading = React.useState(true)
	local hasError, setHasError = React.useState(false)

	local callback = React.useCallback(function()
		profileFramesWidgetsApi.fetchProfileFramesWidgets(fetchInternal)
			:andThen(function(p)
				local widgetContent = if p and p.widgetContent then p.widgetContent else {}
				local hydrateResponseBody = if p then p.hydrateResponseBody else nil

				local mappedWidgetContent = mapWidgetContentToFrameItems.mapWidgetContentToFrameItems(
					widgetContent,
					hydrateResponseBody
				)

				setHasError(false)
				setFrameItems(mappedWidgetContent)
				setIsLoading(false)
			end)
			:catch(function(_)
				EditProfileImageAnalytics.logFetchFailure({ assetType = "frames" })
				setHasError(true)
				setFrameItems({})
				setIsLoading(false)
			end)
	end, {})

	local refetch = React.useCallback(function()
		setIsLoading(true)
		setHasError(false)
		callback()
	end, { callback })

	React.useEffect(function()
		callback()
	end, { callback })

	return {
		frameItems = frameItems,
		isLoading = isLoading,
		hasError = hasError,
		refetch = refetch,
	}
end

return useProfileFrames