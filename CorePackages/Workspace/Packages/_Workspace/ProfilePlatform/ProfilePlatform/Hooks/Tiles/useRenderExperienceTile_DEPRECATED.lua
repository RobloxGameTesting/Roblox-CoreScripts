local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local useNavigation = require(parent.Navigation).useNavigation
local OpenGameDetails = require(parent.GameDetail).OpenGameDetails

local UIBlox = require(parent.UIBlox)
local ExperienceTileV3 = UIBlox.App.Tile.ExperienceTileV3
local useStyle = UIBlox.Core.Style.useStyle

local UserLib = require(parent.UserLib)
local Constants = UserLib.Utils.Constants

local Types = require(ProfilePlatform.Common.Types)

local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions

local function useRenderSquareExperienceTile(value: string?, callback, _)
	local dispatch = useDispatch()
	local navigation = useNavigation()
	local style = useStyle()

	value = value or "ProfileExperienceTile_"

	local callback2 = React.useCallback(
		function(p, layoutOrder: number, _, p2: number?)
			local function onActivated()
				if callback then
					callback(p, layoutOrder, p2)
				end

				dispatch(OpenGameDetails(p.experienceId, navigation, {
					mountAsFullView = false,
					showBackButton = true,
				}))
			end

			local gameIcon = Constants.RbxthumbTypes.GameIcon
			local rbxthumb = getRbxthumbWithTypeSizeAndOptions(p.experienceId, gameIcon, 150)

			return React.createElement("Frame", {
				LayoutOrder = layoutOrder,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, {
				Tile = React.createElement(ExperienceTileV3, {
					contextTextLineCount = 1,
					experienceName = p.name,
					thumbnail = rbxthumb,
					hasBackground = false,
					isHoverEnabled = false,
					hasOutline = false,
					onActivated = onActivated,
					styleProps = {
						bottomContentPadding = {
							Left = 0,
							Right = 0,
							Top = style.Tokens.Padding.Small,
							Bottom = style.Tokens.Padding.Small,
						},
					},
				}),
			}), `{value}{p.experienceId}_`
		end,
		{
			dispatch,
			navigation,
			style.Tokens.Padding.Small,
			callback,
			value,
		}
	)
	return callback2
end

return useRenderSquareExperienceTile