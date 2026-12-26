local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local useNavigation = require(parent.Navigation).useNavigation
local OpenGameDetails = require(parent.GameDetail).OpenGameDetails

local ExperienceTile = require(ProfilePlatform.BaseComponents.Tiles.ExperienceTile)

local Types = require(ProfilePlatform.Common.Types)

local function useRenderExperienceTile(impressionsTag: string, value: string?, callback, showFooter: boolean?)
	local dispatch = useDispatch()
	local navigation = useNavigation()

	value = value or "ProfileExperienceTile_"
	local callback2 = React.useCallback(function(p, p2, p3)
		return function()
			if callback then
				callback(p, p2, p3)
			end
			dispatch(OpenGameDetails(p.experienceId, navigation, {
				mountAsFullView = false,
				showBackButton = true,
			}))
		end
	end, { callback, dispatch, navigation })

	local callback3 = React.useCallback(
		function(item, index: number, _, p: number?)
			return React.createElement(ExperienceTile, {
				item = item,
				index = index,
				onActivated = callback2(item, index, p),
				impressionsTag = impressionsTag,
				showFooter = showFooter,
			}), `{value}{item.experienceId}_`
		end,
		{ impressionsTag, callback2, value }
	)
	return callback3
end

return useRenderExperienceTile