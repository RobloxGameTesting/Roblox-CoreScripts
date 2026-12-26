local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local LibraryTypes = require(script.Parent.LibraryTypes)
local ModelViewport = require(BuildExperience.Components.Library.ModelViewport)
local FFlagBuildExperienceLibraryTilePlayback = require(BuildExperience.Flags.FFlagBuildExperienceLibraryTilePlayback)
local FFlagBuildExperienceLibraryFolderIcon = require(BuildExperience.Flags.FFlagBuildExperienceLibraryFolderIcon)

local Image = Foundation.Image
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize

local function LibraryTile(props)
	local tokens = Foundation.Hooks.useTokens()
	local scaledValue = Foundation.Hooks.useScaledValue(136)
	local scaledValue2 = Foundation.Hooks.useScaledValue(168)
	local selectable = props.onActivated ~= nil
	local tileKey = props.tileKey or props.itemId or props.displayName
	local folderPreview = if FFlagBuildExperienceLibraryFolderIcon and props.isFolder then nil else props.folderPreview
	local v = props.isFolder and folderPreview == nil
	local model = if folderPreview ~= nil then folderPreview.model else props.model
	local image = if folderPreview ~= nil then folderPreview.image else props.thumbnail

	local name
	if v then
		name = IconName.Folder
	elseif props.itemKind == "Sound" then
		name = IconName.Speaker
	elseif props.itemKind == "Image" then
		name = IconName.Image
	else
		name = IconName.TwoStackedSquares
	end
	local media
	if props.itemKind == "Image" and image ~= nil then
		media = React.createElement(Image, {
			Image = image,
			ScaleType = Enum.ScaleType.Fit,
			tag = "size-full",
			testId = `Library.Tile.{tileKey}.Image`,
		})
	elseif model ~= nil then
		media = React.createElement(ModelViewport, {
			model = model,
			unavailableText = props.unavailableText,
			backgroundTransparency = 1,
			size = UDim2.fromScale(1, 1),
			isInteractive = false,
			testId = `Library.Tile.{tileKey}.Model`,
		})
	else
		media = React.createElement(Icon, {
			name = name,
			size = if v or props.itemKind == "Sound" then tokens.Size.Size_900 else IconSize.Large,
			style = tokens.Color.Content.Default,
			testId = `Library.Tile.{tileKey}.Icon`,
		})
	end
	local thumbnail = React.createElement(View, {
		LayoutOrder = 1,
		Size = props.mediaSize or UDim2.fromScale(1, 0),
		aspectRatio = if props.mediaSize == nil then 1 else nil,
		tag = "align-x-center align-y-center radius-medium clip bg-shift-200",
		testId = `Library.Tile.{tileKey}.MediaFrame`,
	}, { Media = media })
	local onTogglePlayback = props.onTogglePlayback
	if FFlagBuildExperienceLibraryTilePlayback and onTogglePlayback ~= nil then
		thumbnail = React.createElement(View, {
			LayoutOrder = 1,
			Size = props.mediaSize or UDim2.fromScale(1, 0),
			aspectRatio = if props.mediaSize == nil then 1 else nil,
			tag = "radius-medium clip bg-shift-200",
			testId = `Library.Tile.{tileKey}.MediaFrame`,
		}, {
			Media = React.createElement(View, { tag = "align-x-center align-y-center size-full" }, { Media = media }),
			Playback = React.createElement(
				View,
				{ ZIndex = 2, tag = "position-bottom-right anchor-bottom-right auto-xy padding-small" },
				{
					Button = React.createElement(IconButton, {
						icon = if props.isSoundPlaying then IconName.PauseLarge else IconName.PlayLarge,
						isCircular = true,
						onActivated = onTogglePlayback,
						size = InputSize.Small,
						testId = `Library.Tile.{tileKey}.Playback`,
						variant = ButtonVariant.Emphasis,
					}),
				}
			),
		})
	end
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		onActivated = props.onActivated,
		selection = { Selectable = selectable },
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		Size = props.Size
			or (if props.compact then UDim2.fromOffset(tokens.Size.Size_2400, scaledValue) else UDim2.fromOffset(tokens.Size.Size_3000, scaledValue2)),
		tag = {
			["radius-medium"] = true,
			["col gap-small"] = not props.compact,
		},
		testId = `Library.Tile.{tileKey}`,
	}, {
		Thumbnail = thumbnail,
		Content = React.createElement(View, {
			LayoutOrder = 2,
			tag = {
				["col position-bottom-left anchor-bottom-left size-full-800"] = props.compact,
				["col size-full-0 auto-y"] = not props.compact,
			},
			testId = `Library.Tile.{tileKey}.Content`,
		}, {
			Title = React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.displayName,
				TextYAlignment = Enum.TextYAlignment.Top,
				Size = UDim2.new(1, 0, 0, if props.compact then tokens.Size.Size_600 else tokens.Size.Size_1000),
				tag = "text-title-medium text-align-x-left text-truncate-end content-emphasis",
			}),
		}),
	})
end

return React.memo(LibraryTile)