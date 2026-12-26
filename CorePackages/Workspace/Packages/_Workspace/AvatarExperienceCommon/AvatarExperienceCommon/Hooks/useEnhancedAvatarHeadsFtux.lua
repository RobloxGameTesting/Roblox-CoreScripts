local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Navigation = require(parent.Navigation)
local SafeAppStorageService = require(AvatarExperienceCommon.Lib.SafeAppStorageService)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute
local useNavigation = Navigation.useNavigation
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local useIsSpatial = require(parent.Responsive).useIsSpatial

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXEnhancedAvatarHeadsFtuxUseMemStorage = AvatarExperienceFlags.FFlagAXEnhancedAvatarHeadsFtuxUseMemStorage
local FIntAXEnhancedAvatarHeadsFtuxDelay = AvatarExperienceFlags.FIntAXEnhancedAvatarHeadsFtuxDelay

local function fn(p)
	return p.ScreenSize
end

local function useEnhancedAvatarHeadsFtux()
	local navigation = useNavigation()
	local avatarRoute = useAvatarRoute()
	local screenSize = useSelector(fn)

	local name = React.useMemo(function()
		return avatarRoute and avatarRoute.opaque and avatarRoute.opaque.name
	end, { avatarRoute })

	local callback = React.useCallback(function()
		return SafeAppStorageService.getItem("AXEnhancedAvatarHeadsFtux", FFlagAXEnhancedAvatarHeadsFtuxUseMemStorage)
	end, {})

	local callback2 = React.useCallback(function()
		SafeAppStorageService.setItem("AXEnhancedAvatarHeadsFtux", "true", FFlagAXEnhancedAvatarHeadsFtuxUseMemStorage)
		SafeAppStorageService.flush()
	end, {})

	local isSpatial = useIsSpatial()

	React.useEffect(
		function()
			if isSpatial then
				return
			end

			local result = callback()

			if result == "true" then
				return
			end

			if name ~= AvatarScreen.AvatarEditor then
				return
			end

			local thread = task.delay(FIntAXEnhancedAvatarHeadsFtuxDelay / 1000, function()
				navigation.navigate(AvatarScreen.EnhancedAvatarHeadsFtuxPrompt, {
					screenSize = screenSize,
					onConfirm = function()
						callback2()
					end,
				})
			end)

			return function()
				if thread then
					task.cancel(thread)
				end
			end
		end,
		{
			callback,
			callback2,
			name,
			screenSize,
			navigation,
			isSpatial,
		}
	)
end

return useEnhancedAvatarHeadsFtux