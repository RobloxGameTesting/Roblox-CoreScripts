local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)

local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildExperienceInGameShellComposer = require(parent.SharedFlags).FFlagBuildExperienceInGameShellComposer

local useLocalization = Localization.Hooks.useLocalization

local function useCaptureToChat(callback, callback2)
	local captureToAttach, setCaptureToAttach = React.useState(nil)
	local localization = useLocalization({
		addImages = LocalizationStrings.CHAT_CAPTURE_GALLERY_TITLE,
	})

	local callback3 = React.useCallback(function()
		callback2({
			toastAction = {
				text = localization.addImages,
				onActivated = function(p)
					setCaptureToAttach(p)
					callback()
				end,
			},
		})
	end, { callback, callback2, localization.addImages })
	local onCaptureAttached = React.useCallback(function()
		setCaptureToAttach(nil)
	end, {})

	local state = {
		captureToAttach = captureToAttach,
		onCaptureActivated = if callback2 ~= nil then callback3 else nil,
		onCaptureAttached = onCaptureAttached,
	}
	if FFlagBuildExperienceInGameShellComposer then
		local onAutoAttachCaptureActivated = React.useCallback(function()
			callback2({
				toastAction = {
					text = localization.addImages,
					onActivated = setCaptureToAttach,
					autoActivate = true,
				},
			})
		end, { callback2, localization.addImages })
		if callback2 ~= nil then
			state.onAutoAttachCaptureActivated = onAutoAttachCaptureActivated
		end
	end
	return state
end

return useCaptureToChat