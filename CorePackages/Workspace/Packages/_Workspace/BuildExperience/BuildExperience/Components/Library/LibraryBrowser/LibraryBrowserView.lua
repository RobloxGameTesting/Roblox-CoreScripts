local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local AppComposition = require(parent.AppComposition)
local Display = require(parent.Display)
local SignalsReact = require(parent.SignalsReact)

local LibraryTile = require(script.Parent.Parent.LibraryTile)
local LibraryTypes = require(script.Parent.Parent.LibraryTypes)
local LibraryWorldCutoutView = require(script.Parent.Parent.LibraryWorldCutout.LibraryWorldCutoutView)
local useHardwareInsets = require(BuildExperience.Components.ChatSheet.useHardwareInsets)

local Icon = Foundation.Icon
local ScrollView = Foundation.ScrollView
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View

local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local Radius = Foundation.Enums.Radius
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility

local function renderLoadingTiles(p: string, offset: number, p2: number, tokens)
	local children = {}
	for i = 1, 4 do
		children[tostring(i)] = React.createElement(View, {
			LayoutOrder = i,
			Size = UDim2.fromOffset(p2, p2 + tokens.Size.Size_1000),
			tag = "col gap-small",
			testId = `Library.Category.{p}.Skeleton.{i}`,
		}, {
			Thumbnail = React.createElement(Skeleton, {
				LayoutOrder = 1,
				Size = UDim2.fromOffset(p2, p2),
				radius = Radius.Medium,
			}),
			Title = React.createElement(Skeleton, {
				LayoutOrder = 2,
				Size = UDim2.fromOffset(tokens.Size.Size_1800, tokens.Size.Size_400),
				radius = Radius.Small,
			}),
		})
	end

	return React.createElement(ScrollView, {
		Size = UDim2.new(1, 0, 0, p2 + tokens.Size.Size_1000),
		scroll = {
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			CanvasSize = UDim2.fromOffset(0, 0),
			ScrollingDirection = Enum.ScrollingDirection.X,
			scrollBarVisibility = ScrollBarVisibility.None,
		},
		testId = `Library.Category.{p}.Skeleton`,
	}, {
		Content = React.createElement(View, {
			padding = { left = UDim.new(0, offset), right = UDim.new(0, offset) },
			tag = "row gap-small size-0-full auto-x",
		}, children),
	})
end

local function renderCategory(props, layoutOrder: number, offset: number, p: number, tokens)
	local yOffset = p + tokens.Size.Size_1000
	local children = {}
	local categoryKey = props.categoryKey or props.itemKind
	for layoutOrder2, item in props.items do
		children[item.tileKey or item.itemId or tostring(layoutOrder2)] = React.createElement(LibraryTile, {
			compact = true,
			tileKey = item.tileKey,
			itemId = item.itemId,
			itemKind = item.itemKind,
			isFolder = item.isFolder,
			folderPreview = item.folderPreview,
			displayName = item.displayName,
			unavailableText = item.unavailableText,
			thumbnail = item.thumbnail,
			model = item.model,
			onActivated = item.onActivated,
			isSoundPlaying = item.isSoundPlaying,
			onTogglePlayback = item.onTogglePlayback,
			LayoutOrder = layoutOrder2,
			Size = UDim2.fromOffset(p, yOffset),
			mediaSize = UDim2.fromOffset(p, p),
		})
	end
	local isReady = props.status == "Ready"
	local onOpenCategory = if isReady then props.onOpenCategory else nil

	local content
	if props.status == "Loading" or props.status == "NotReady" then
		content = renderLoadingTiles(categoryKey, offset, p, tokens)
	else
		content = React.createElement(ScrollView, {
			onCanvasPositionChanged = props.onScrollChanged,
			onAbsoluteCanvasSizeChanged = props.onScrollChanged,
			onAbsoluteWindowSizeChanged = props.onScrollChanged,
			Size = UDim2.new(1, 0, 0, yOffset),
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.X,
				CanvasSize = UDim2.fromOffset(0, 0),
				ScrollingDirection = Enum.ScrollingDirection.X,
				scrollBarVisibility = ScrollBarVisibility.None,
			},
			testId = `Library.Section.{categoryKey}.Carousel`,
		}, {
			Content = React.createElement(View, {
				padding = { left = UDim.new(0, offset), right = UDim.new(0, offset) },
				tag = "row gap-small size-0-full auto-x",
			}, children),
		})
	end

	return React.createElement(View, {
		LayoutOrder = layoutOrder,
		tag = "col gap-large size-full-0 auto-y",
		testId = `Library.Category.{categoryKey}`,
	}, {
		Header = React.createElement(View, {
			LayoutOrder = 1,
			onActivated = onOpenCategory,
			selection = { Selectable = onOpenCategory ~= nil },
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			padding = { left = UDim.new(0, offset), right = UDim.new(0, offset) },
			tag = "row align-y-center gap-xsmall size-full-600",
			testId = `Library.Category.{categoryKey}.Header`,
		}, {
			Title = React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.title,
				tag = "auto-xy text-heading-small text-align-x-left content-emphasis",
				testId = `Library.Section.{categoryKey}.Title`,
			}),
			Chevron = if onOpenCategory ~= nil
				then React.createElement(Icon, {
					LayoutOrder = 2,
					name = IconName.ChevronLargeRight,
					size = IconSize.Small,
					style = tokens.Color.Content.Default,
					testId = `Library.Category.{categoryKey}.Header.Chevron`,
				})
				else nil,
		}),

		Cells = React.createElement(View, {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, yOffset),
			testId = `Library.Category.{categoryKey}.Cells`,
		}, { Content = content }),
	})
end

local function LibraryBrowserView(props)
	local margin = AppComposition.useCompositionLayout().margin
	local bottom = useHardwareInsets().bottom
	local tokens = Foundation.Hooks.useTokens()
	local scaledValue = Foundation.Hooks.useScaledValue(160)
	local signalState = SignalsReact.useSignalState(Display.GetDisplayStore(false).getDisplaySize)
	local v = if signalState == Enum.DisplaySize.Small then tokens.Size.Size_2400 else scaledValue
	local children = {}
	for k, category in props.categories do
		children[category.categoryKey or category.itemKind] = renderCategory(category, k, margin, v, tokens)
	end

	if props.status == "Loading" or props.status == "NotReady" then
		children = {}
		for layoutOrder, v2 in { "Model", "Image", "Sound" } do
			children[v2] = React.createElement(View, {
				LayoutOrder = layoutOrder,
				tag = "col gap-large size-full-0 auto-y",
				testId = `Library.Section.{v2}.Skeleton`,
			}, {
				Heading = React.createElement(View, {
					LayoutOrder = 1,
					padding = { left = UDim.new(0, margin), right = UDim.new(0, margin) },
					tag = "size-full-0 auto-y",
				}, {
					Skeleton = React.createElement(Skeleton, {
						Size = UDim2.fromOffset(tokens.Size.Size_2800, tokens.Size.Size_600),
						radius = Radius.Small,
						testId = `Library.Section.{v2}.HeadingSkeleton`,
					}),
				}),
				Cards = React.createElement(
					View,
					{ LayoutOrder = 2, tag = "size-full-0 auto-y" },
					{ Content = renderLoadingTiles(v2, margin, v, tokens) }
				),
			})
		end
	elseif #props.categories == 0 then
		children.Empty = React.createElement(Text, {
			Text = props.strings.empty,
			tag = "size-full-0 auto-y padding-large text-body-medium text-align-x-center content-muted",
		})
	end
	local worldCutout = props.worldCutout
	if worldCutout ~= nil then
		children.WorldCutout = React.createElement(LibraryWorldCutoutView, {
			LayoutOrder = 0,
			inset = margin,
			isLoading = props.status == "Loading" or props.status == "NotReady",
			title = worldCutout.title,
			onActivated = worldCutout.onActivated,
			onRectChanged = worldCutout.onRectChanged,
		})
	end

	local content = React.createElement(View, {
		padding = { bottom = UDim.new(0, tokens.Padding.Small + bottom) },
		tag = "col size-full-0 auto-y padding-top-medium",
		testId = "Library.Browser.Content",
	}, {
		Categories = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col gap-large size-full-0 auto-y" },
			children
		),
	})

	return React.createElement(
		View,
		{ tag = "col size-full", testId = "Library.Browser" },
		{
			Body = React.createElement(ScrollView, {
				LayoutOrder = 1,
				tag = "fill size-full-0",
				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.fromOffset(0, 0),
					ScrollingDirection = Enum.ScrollingDirection.Y,
				},
			}, { Content = content }),
		}
	)
end

return LibraryBrowserView