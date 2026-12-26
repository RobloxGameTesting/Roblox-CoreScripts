local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")
local parent = AvatarExperienceNavigation.Parent

local Cryo = require(parent.Cryo)
local AppPage = require(parent.RobloxAppEnums).AppPage
local AvatarScreenProperties = require(AvatarExperienceNavigation.AvatarRoute.AvatarScreenProperties)
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local SharedFlags = require(parent.SharedFlags)
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function NavigateDownToAvatarScreen(routeName: string, detail: string?, options)
	local avatarScreenProperty = AvatarScreenProperties[routeName]
	local isTransparent = avatarScreenProperty and avatarScreenProperty.isTransparent
	return function(object)
		local v = {
			name = isTransparent and AppPage.AvatarExperienceWrapperTransparent or AppPage.AvatarExperienceWrapper,
			detail = detail,
			extraProps = {
				routeName = routeName,
				params = Cryo.Dictionary.join(options or {}, { detail = detail }),
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
			return
		end
		return object:dispatch(navigateDown(v))
	end
end

return NavigateDownToAvatarScreen