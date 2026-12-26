local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local Image = Foundation.Image
local View = Foundation.View
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local Badge = Foundation.Badge
local Menu = Foundation.Menu

local BadgeVariant = Foundation.Enums.BadgeVariant
local BadgeShape = Foundation.Enums.BadgeShape
local BadgeSize = Foundation.Enums.BadgeSize
local IconPosition = Foundation.Enums.IconPosition
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide

local useTokens = Foundation.Hooks.useTokens

local types = require(script.Parent.types)

local function FilmstripSlot(props)
	local localization = useLocalization({ video = LocalizationStrings.MEDIA_SELECTION_VIDEO })
	local video = localization.video
	local tokens = useTokens()
	local color3
	if props.isSelected then
		color3 = tokens.Color.Content.Emphasis.Color3
	else
		color3 = tokens.Color.Stroke.Default.Color3
	end
	local transparency = if props.isSelected then 0 else tokens.Color.Stroke.Default.Transparency
	local thickness = if props.isSelected then tokens.Stroke.Thick else tokens.Stroke.Standard

	if not props.isFilled then
		return React.createElement(
			Menu,
			{
				tag = "size-full",
				isOpen = props.isMenuOpen or false,
				items = props.menuItems or { { items = {} } },
				side = PopoverSide.Top,
				align = PopoverAlign.Center,
				onPressedOutside = props.onMenuClose,
				onActivated = props.onMenuActivated,
				LayoutOrder = props.LayoutOrder,
			},
			React.createElement(View, {
				tag = {
					["radius-large"] = true,
					["bg-surface-200"] = true,
					["size-full-2700"] = true,
					["aspect-1-1"] = props.aspectRatio == "square",
					["aspect-16-9"] = props.aspectRatio == "wide",
				},
			}, {
				Stroke = React.createElement("UIStroke", {
					Color = color3,
					Transparency = transparency,
					Thickness = thickness,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
				TouchArea = React.createElement("TextButton", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Text = "",
					ZIndex = 1,
					[React.Event.Activated] = props.onEmptySlotPressed or function() end,
				}),
				PlusIcon = React.createElement(View, {
					Size = UDim2.fromScale(1, 1),
					tag = "align-x-center align-y-center",
				}, {
					IconElement = React.createElement(Icon, {
						name = IconName.PlusSmall,
						size = IconSize.Medium,
						tag = "auto-xy content-default",
					}),
				}),
			})
		)
	end

	return React.createElement(
		Menu,
		{
			isOpen = props.isMenuOpen or false,
			items = props.menuItems or { { items = {} } },
			side = PopoverSide.Top,
			align = PopoverAlign.Center,
			onPressedOutside = props.onMenuClose,
			onActivated = props.onMenuActivated,
			size = InputSize.Medium,
			LayoutOrder = props.LayoutOrder,
		},
		React.createElement(View, {
			tag = {
				["radius-large"] = true,
				["size-full-2700"] = true,
				["aspect-1-1"] = props.aspectRatio == "square",
				["aspect-16-9"] = props.aspectRatio == "wide",
			},
			LayoutOrder = props.LayoutOrder,
		}, {
			Stroke = React.createElement("UIStroke", {
				Color = color3,
				Transparency = transparency,
				Thickness = thickness,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			TouchArea = React.createElement("TextButton", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = "",
				ZIndex = 2,
				[React.Event.Activated] = props.onSelect,
			}),
			ImageClip = if props.isLoading
				then React.createElement(View, { tag = "size-full radius-large bg-surface-200" })
				elseif props.assetSource and props.mediaType == "video" then React.createElement("VideoFrame", {
					Size = UDim2.fromScale(1, 1),
					Video = props.assetSource,
					Looped = false,
					Playing = false,
					Volume = 0,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
				}, {
					UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 12) }),
				})
				elseif props.assetSource then React.createElement(
					View,
					{ tag = "size-full radius-large clip" },
					{
						Thumbnail = React.createElement(Image, {
							Image = props.assetSource,
							tag = "size-full radius-large",
							ScaleType = Enum.ScaleType.Crop,
						}),
					}
				)
				else nil,

			EditButton = if props.isSelected and props.onEditPressed
				then React.createElement(View, {
					tag = "auto-xy radius-circle bg-over-media-0 padding-xxsmall",
					Position = UDim2.new(1, -tokens.Gap.Small, 0, tokens.Gap.Small),
					AnchorPoint = Vector2.new(1, 0),
					ZIndex = 3,
				}, {
					Button = React.createElement(IconButton, {
						icon = IconName.Pencil,
						size = InputSize.XSmall,
						onActivated = props.onEditPressed,
					}),
				})
				else nil,

			VideoBadge = if props.mediaType == "video"
				then React.createElement(Badge, {
					Position = UDim2.fromOffset(tokens.Gap.Small, tokens.Gap.Small),
					ZIndex = 3,
					icon = {
						name = IconName.PlaySmall,
						position = IconPosition.Left,
					},
					text = video,
					variant = BadgeVariant.OverMedia,
					shape = BadgeShape.Pill,
					size = BadgeSize.Small,
				})
				else nil,
		})
	)
end

return FilmstripSlot