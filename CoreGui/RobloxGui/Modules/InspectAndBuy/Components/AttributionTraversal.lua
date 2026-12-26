local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local UIBlox = require(CorePackages.Packages.UIBlox)

local React = require(CorePackages.Packages.React)

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useStyle = UIBlox.Core.Style.useStyle

local useSelector = require(CorePackages.Workspace.Packages.RoactUtils).Hooks.RoactRodux.useSelector
local useDispatch = require(CorePackages.Workspace.Packages.RoactUtils).Hooks.RoactRodux.useDispatch
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local useScreenSize = require(CoreGui.RobloxGui.Modules.Common.Hooks.useScreenSize)
local ExperienceService = require(CorePackages.Workspace.Packages.ExperienceService).ExperienceService

local parent = script.Parent.Parent
local CloseOverlay = require(parent.Actions.CloseOverlay)

local function AttributionTraversal(props)
	local dispatch = useDispatch()
	local screenSize = useScreenSize()
	local style = useStyle()

	local onActivated = React.useCallback(function()
		dispatch(CloseOverlay())
	end, { dispatch })

	local onActivated2 = React.useCallback(function()
		local v = { placeId = props.rootPlaceId }

		ExperienceService:LaunchExperience(v)
		dispatch(CloseOverlay())
	end, { dispatch, props.rootPlaceId })

	local result = useSelector(function(p)
		return p.locale
	end)

	local theme = style.Theme
	local font = style.Font
	local name = props.name or ""

	return React.createElement(InteractiveAlert, {
		title = RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Attribution.GoToExperience", result),
		middleContent = function()
			return React.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, style.Tokens.Size.Size_300),
				}),
				ExperienceThumbnailFrame = React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(150, 150),
					BackgroundColor3 = theme.BackgroundContrast.Color,
					BorderSizePixel = 0,
					LayoutOrder = 1,
					ClipsDescendants = true,
				}, {
					ExperienceThumbnail = React.createElement(ImageSetLabel, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Image = string.format(
							"rbxthumb://type=GameIcon&id=%s&w=%d&h=%d",
							tostring(props.universeId),
							150,
							150
						),
						Size = UDim2.fromScale(1, 1),
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
					}, {
						RoundCorner = React.createElement("UICorner", {
							CornerRadius = UDim.new(0, style.Tokens.Radius.Medium),
						}),
					}),
				}),
				BodyText = React.createElement(StyledTextLabel, {
					text = RobloxTranslator:FormatByKeyForLocale(
						"InGame.InspectMenu.Attribution.GoToDescription",
						result,
						{ EXPERIENCE_NAME = name }
					),
					fontStyle = font.Body,
					colorStyle = theme.TextDefault,
					layoutOrder = 2,
					automaticSize = Enum.AutomaticSize.Y,
					size = UDim2.fromScale(1, 0),
					textXAlignment = Enum.TextXAlignment.Center,
					lineHeight = 1,
				}),
			})
		end,
		buttonStackInfo = {
			buttons = {
				{
					props = {
						onActivated = onActivated,
						text = RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Action.Cancel", result),
						layoutOrder = 0,
					},
					isDefaultChild = true,
				},
				{
					buttonType = ButtonType.PrimaryContextual,
					props = {
						onActivated = onActivated2,
						text = RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Action.Go", result),
						layoutOrder = 2,
					},
					isDefaultChild = false,
				},
			},
		},
		isMiddleContentFocusable = false,
		screenSize = screenSize,
	})
end

return AttributionTraversal