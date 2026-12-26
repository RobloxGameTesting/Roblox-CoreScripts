local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local React = require(parent.React)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local InputHandlers = require(parent.InputHandlers)

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppMediaGalleryGamepadSupport = SharedFlags.FFlagLuaAppMediaGalleryGamepadSupport

local MediaGalleryTypes = require(MediaGallery.MediaGalleryTypes)

local function useCarouselGamepadInput(data)
	local callback = React.useCallback(function()
		if data.onFullscreenToggle then
			data.onFullscreenToggle()
		end
	end, { data.onFullscreenToggle })

	local callback2 = React.useCallback(function()
		if data.isVideoActive then
			data.toggleMuteSignal:fire()
		end
	end, { data.toggleMuteSignal, data.isVideoActive })

	local result = React.useMemo(function()
		return {
			[Enum.KeyCode.ButtonL1] =
				if FFlagLuaAppMediaGalleryGamepadSupport then nil else FocusNavigationEventNameEnum.TabBackward,
			[Enum.KeyCode.ButtonR1] =
				if FFlagLuaAppMediaGalleryGamepadSupport then nil else FocusNavigationEventNameEnum.TabForward,
			[Enum.KeyCode.ButtonL2] =
				if FFlagLuaAppMediaGalleryGamepadSupport then FocusNavigationEventNameEnum.PageBackward else nil,

			[Enum.KeyCode.ButtonR2] =
				if FFlagLuaAppMediaGalleryGamepadSupport then FocusNavigationEventNameEnum.PageForward else nil,

			[Enum.KeyCode.ButtonA] = if FFlagLuaAppMediaGalleryGamepadSupport and data.isVideoActive and data.isVideoReady
				then (if data.isVideoPlaying then FocusNavigationEventNameEnum.PauseVideo else FocusNavigationEventNameEnum.PlayVideo)
				else nil,

			[Enum.KeyCode.ButtonR3] = if data.isFullscreen
				then FocusNavigationEventNameEnum.ExitFullscreen
				else FocusNavigationEventNameEnum.Fullscreen,
			[Enum.KeyCode.ButtonL3] = if not data.isVideoActive then nil
				elseif data.isMuted
				then FocusNavigationEventNameEnum.Unmute
				else FocusNavigationEventNameEnum.Mute,
		}
	end, {
		data.isFullscreen,
		data.isMuted,
		data.isVideoActive,
		if FFlagLuaAppMediaGalleryGamepadSupport then data.isVideoPlaying else nil,
		if FFlagLuaAppMediaGalleryGamepadSupport then data.isVideoReady else nil,
	})

	local dict = React.useMemo(function()
		local dict = {
			[FocusNavigationEventNameEnum.Fullscreen] = {
				handler = InputHandlers.onRelease(callback),
			},
			[FocusNavigationEventNameEnum.ExitFullscreen] = {
				handler = InputHandlers.onRelease(callback),
			},
			[FocusNavigationEventNameEnum.Mute] = {
				handler = InputHandlers.onRelease(callback2),
			},
			[FocusNavigationEventNameEnum.Unmute] = {
				handler = InputHandlers.onRelease(callback2),
			},
		}

		if FFlagLuaAppMediaGalleryGamepadSupport then
			dict[FocusNavigationEventNameEnum.PageBackward] = {
				handler = InputHandlers.onPress(data.scrollLeft),
			}
			dict[FocusNavigationEventNameEnum.PageForward] = {
				handler = InputHandlers.onPress(data.scrollRight),
			}

			dict[FocusNavigationEventNameEnum.PlayVideo] = { handler = InputHandlers.onRelease(function() end) }
			dict[FocusNavigationEventNameEnum.PauseVideo] = { handler = InputHandlers.onRelease(function() end) }
		else
			dict[FocusNavigationEventNameEnum.TabBackward] = {
				handler = InputHandlers.onRelease(data.scrollLeft),
			}
			dict[FocusNavigationEventNameEnum.TabForward] = {
				handler = InputHandlers.onRelease(data.scrollRight),
			}
		end

		return dict
	end, { data.scrollLeft, data.scrollRight, callback, callback2 })

	local eventMap = ReactFocusNavigation.useEventMap(result)
	return (ReactFocusNavigation.useEventHandlerMap(dict, eventMap))
end

return useCarouselGamepadInput