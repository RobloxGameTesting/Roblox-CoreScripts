local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent

local Responsive = require(parent.Responsive)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useDeviceType = require(parent.RobloxAppHooks).useDeviceType

local SharedFlags = require(parent.SharedFlags)
local FFlagSocialCarouselUseConsolePolicyForCta = SharedFlags.FFlagSocialCarouselUseConsolePolicyForCta
local FFlagMobileGameJoinCardGamepadSupport = SharedFlags.FFlagMobileGameJoinCardGamepadSupport
local FFlagDesktopGameJoinCardGamepadSupport = SharedFlags.FFlagDesktopGameJoinCardGamepadSupport
local FFlagConsoleOpenMobileGameJoinCard = SharedFlags.FFlagConsoleOpenMobileGameJoinCard
local FFlagConsoleOpenGameJoinCard = SharedFlags.FFlagConsoleOpenGameJoinCard

local DeviceType = RobloxAppEnums.DeviceType

local JoinCardSurface = require(GameJoinCard.Enums.JoinCardSurface)

local function resolveJoinCardSurface(data)
	local isDirectional = data.preferredInput == Responsive.Input.Directional
	local deviceType = data.deviceType

	local currentIsDirectional = isDirectional
	if FFlagSocialCarouselUseConsolePolicyForCta or FFlagMobileGameJoinCardGamepadSupport then
		currentIsDirectional = data.useConsoleGameJoinCard
	end
	if FFlagDesktopGameJoinCardGamepadSupport and deviceType == DeviceType.Desktop then
		currentIsDirectional = false
	end

	local isPhone = deviceType == DeviceType.Phone or deviceType == DeviceType.Tablet

	local v = (if FFlagMobileGameJoinCardGamepadSupport then isPhone or data.preferredInput == Responsive.Input.Touch else data.preferredInput == Responsive.Input.Touch)
		or FFlagConsoleOpenMobileGameJoinCard and currentIsDirectional

	local surface = JoinCardSurface.DesktopPopover
	if currentIsDirectional and not (FFlagConsoleOpenMobileGameJoinCard and v or FFlagConsoleOpenGameJoinCard) then
		surface = JoinCardSurface.ConsoleMenu
	elseif v then
		surface = JoinCardSurface.MobileSheet
	end

	local isConsoleCard
	if FFlagDesktopGameJoinCardGamepadSupport then
		isConsoleCard = isDirectional and deviceType ~= DeviceType.Desktop
	else
		isConsoleCard = isDirectional
	end

	if FFlagConsoleOpenGameJoinCard then
		isConsoleCard = currentIsDirectional
	end

	return {
		surface = surface,
		preferredInput = data.preferredInput,
		isPhoneOrTablet = isPhone,
		isDirectionalInput = isDirectional,
		isConsoleCard = isConsoleCard,
	}
end

local function useJoinCardSurface()
	local deviceType
	if FFlagMobileGameJoinCardGamepadSupport or FFlagDesktopGameJoinCardGamepadSupport then
		deviceType = useDeviceType()
	end

	local preferredInput = Responsive.usePreferredInput()

	local useConsoleGameJoinCard = if FFlagSocialCarouselUseConsolePolicyForCta or FFlagMobileGameJoinCardGamepadSupport
		then useAppPolicy(function(p)
			return p.getUseConsoleGameJoinCard()
		end)
		else false

	return resolveJoinCardSurface({
		deviceType = deviceType,
		preferredInput = preferredInput,
		useConsoleGameJoinCard = useConsoleGameJoinCard,
	})
end

return {
	resolveJoinCardSurface = resolveJoinCardSurface,
	useJoinCardSurface = useJoinCardSurface,
}