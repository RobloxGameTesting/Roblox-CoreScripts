local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagEditProfileFramesEnabled = SharedFlags.FFlagEditProfileFramesEnabled
local React = require(parent.React)
local useUserAvatarConfigurations = require(AvatarExperienceProfilePictureEditor.Hooks.useUserAvatarConfigurations)

local Constants = require(AvatarExperienceProfilePictureEditor.Constants)

local function useEditProfileImageDraft(data)
	local savedCloseupConfig = data.savedCloseupConfig
	local savedFrameAssetId = data.savedFrameAssetId
	local isSavedConfigLoading = data.isSavedConfigLoading
	local showFrames = data.showFrames
	local initialFrameAssetId = data.initialFrameAssetId
	local initialFrameSelectionRequestId = data.initialFrameSelectionRequestId
	local isInitialFrameSelectionLoading = data.isInitialFrameSelectionLoading
	local isInitialFrameAvailable = data.isInitialFrameAvailable

	local selectedEmoteId, setSelectedEmoteId = React.useState(nil)
	local selectedFrameId, setSelectedFrameId = React.useState(nil)
	local yRotDeg, setYRotDeg = React.useState(0)
	local distanceScale, setDistanceScale = React.useState(1)

	local ref = React.useRef(false)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(nil)

	local resetFromSavedConfig = React.useCallback(function()
		if isSavedConfigLoading then
			return
		end

		setSelectedEmoteId(savedCloseupConfig.emoteAssetId)
		setYRotDeg(savedCloseupConfig.yRotDeg)
		setDistanceScale(savedCloseupConfig.distanceScale)

		if FFlagEditProfileFramesEnabled and showFrames then
			setSelectedFrameId(savedFrameAssetId or Constants.ProfileFrameNoneId)
		else
			setSelectedFrameId(nil)
		end
	end, { savedCloseupConfig, savedFrameAssetId, isSavedConfigLoading, showFrames })

	React.useEffect(
		function()
			if ref.current or isSavedConfigLoading then
				return
			end
			ref.current = true
			if savedCloseupConfig.emoteAssetId then
				setSelectedEmoteId(savedCloseupConfig.emoteAssetId)
			end
			setYRotDeg(savedCloseupConfig.yRotDeg)
			setDistanceScale(savedCloseupConfig.distanceScale)
		end,
		{
			savedCloseupConfig.emoteAssetId,
			savedCloseupConfig.yRotDeg,
			savedCloseupConfig.distanceScale,
			isSavedConfigLoading,
		}
	)

	React.useEffect(
		function()
			local flag = initialFrameSelectionRequestId ~= nil and initialFrameSelectionRequestId ~= ref3.current

			if
				not FFlagEditProfileFramesEnabled
				or not showFrames
				or ref2.current and not flag
				or isSavedConfigLoading
				or isInitialFrameSelectionLoading
			then
				return
			end

			ref2.current = true
			ref3.current = initialFrameSelectionRequestId
			setSelectedFrameId(
				if initialFrameAssetId ~= nil and isInitialFrameAvailable then initialFrameAssetId else savedFrameAssetId or Constants.ProfileFrameNoneId
			)
		end,
		{
			initialFrameAssetId,
			initialFrameSelectionRequestId,
			isInitialFrameSelectionLoading,
			isInitialFrameAvailable,
			savedFrameAssetId,
			isSavedConfigLoading,
			showFrames,
		}
	)

	local onSelectEmote = React.useCallback(function(p: string)
		setSelectedEmoteId(function(p2): string?
			if p2 == p then
				return nil
			end
			return p
		end)
	end, {})

	local onSelectFrame = React.useCallback(function(p: string)
		setSelectedFrameId(function(p2)
			if p2 == p then
				return Constants.ProfileFrameNoneId
			end
			return p
		end)
	end, {})

	local clearSelectedEmote = React.useCallback(function()
		setSelectedEmoteId(nil)
	end, {})

	return {
		selectedEmoteId = selectedEmoteId,
		selectedFrameId = selectedFrameId,
		yRotDeg = yRotDeg,
		distanceScale = distanceScale,
		onSelectEmote = onSelectEmote,
		onSelectFrame = onSelectFrame,
		onYRotDegChanged = setYRotDeg,
		onDistanceScaleChanged = setDistanceScale,
		clearSelectedEmote = clearSelectedEmote,
		resetFromSavedConfig = resetFromSavedConfig,
	}
end

return useEditProfileImageDraft