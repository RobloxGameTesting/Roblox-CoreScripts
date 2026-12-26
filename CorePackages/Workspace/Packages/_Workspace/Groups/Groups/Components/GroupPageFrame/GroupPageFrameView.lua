local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local useCloseWithBackButton = require(parent.AppBlox).useCloseWithBackButton
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local constants = require(Groups.Common.constants)
local GroupHeaderSkeleton = require(script.Parent.GroupHeaderSkeleton)

local IconName = Foundation.Enums.IconName

local function GroupPageFrameView(props)
	local onCloseActivated = props.onCloseActivated
	local onActivated = React.useCallback(function()
		if onCloseActivated then
			onCloseActivated()
		end
	end, { onCloseActivated })
	local ref = useCloseWithBackButton(nil, if props.includeNavigationHeaderBar then onActivated else nil)
	local tokens = Foundation.Hooks.useTokens()

	local back
	if props.showsBackButton then
		back = React.createElement(Foundation.View, {
			tag = "row align-y-center size-full-1400 padding-x-medium",
			Position = UDim2.fromOffset(0, props.statusBarHeight),
			ZIndex = 2,
			testId = "GroupPageFrame.BackRow",
		}, {
			Button = React.createElement(Foundation.View, {
				tag = "row align-x-center align-y-center size-1000-1000 radius-circle",
				backgroundStyle = tokens.Color.Extended.Black.Black_30,
				stateLayer = { mode = Foundation.Enums.StateLayerMode.Dark },
				cursor = {
					radius = UDim.new(0, tokens.Radius.Circle),
					offset = tokens.Size.Size_150,
					borderWidth = tokens.Stroke.Thicker,
				},
				onActivated = onActivated,
				testId = "GroupPageFrame.Back",
			}, {
				Icon = React.createElement(Foundation.Icon, {
					name = IconName.ChevronLargeLeft,
					size = Foundation.Enums.IconSize.Large,
					style = tokens.Color.Extended.White.White_100,
				}),
			}),
		})
	end

	return React.createElement(Foundation.View, {
		testId = "GroupPageFrame",
		tag = "bg-surface-0",
		Position = UDim2.fromOffset(0, -props.screenTopOffset),
		Size = UDim2.new(1, 0, 1, props.screenTopOffset),
		ref = ref,
	}, {
		Scroll = React.createElement(Foundation.ScrollView, {
			tag = "size-full",
			testId = "GroupPageFrame.Scroll",
			scrollingFrameRef = props.scrollingFrameRef,
			layout = {
				FillDirection = Enum.FillDirection.Vertical,

				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			},
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(1, 0, 0, 0),
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollingEnabled = props.scrollingEnabled,
				scrollBarVisibility = Foundation.Enums.Visibility.Auto,
			},
		}, {
			TopOverlay = if props.topOverlayHeight > 0
				then React.createElement(Foundation.View, {
					LayoutOrder = 0,
					Size = UDim2.new(1, 0, 0, props.topOverlayHeight),
					testId = "GroupPageFrame.TopOverlay",
				})
				else nil,

			Header = if props.headerConfigKey
				then React.createElement(SduiSharedUtilities.SduiFeatureEntryPoint, {
					appPage = AppPage.Groups,
					configKey = props.headerConfigKey,
					identifier = props.headerIdentifier,
					loadTimer = props.headerLoadTimer,
					loadingSlot = React.createElement(GroupHeaderSkeleton, {
						isBelowBack = props.topOverlayHeight > 0,
					}),
					shouldDisplayError = false,
					LayoutOrder = 1,
				})
				else nil,

			Content = React.createElement(Foundation.View, {
				LayoutOrder = 2,
				tag = "size-full-0 auto-y",

				padding = Vector2.new(tokens.Size.Size_800, 0),
				sizeConstraint = {
					MaxSize = Vector2.new(constants.COMMUNITY_CONTENT_MAX_WIDTH + 2 * tokens.Size.Size_800, math.huge),
				},
				testId = "GroupPageFrame.Content",
			}, {
				Clip = React.createElement(
					Foundation.View,
					{ tag = "size-full-0 auto-y clip", testId = "GroupPageFrame.Content.Clip" },
					props.children
				),
			}),
		}),

		Back = back,
		Snackbar = if props.snackbar
			then React.createElement(Foundation.View, {
				tag = "anchor-top-center auto-xy padding-top-large",
				Position = UDim2.new(0.5, 0, 0, props.topOverlayHeight),
				ZIndex = 3,
				testId = "GroupPageFrame.Snackbar",
			}, {
				Snackbar = React.createElement(Foundation.Snackbar_DEPRECATED, {
					title = props.snackbar.title,
					icon = props.snackbar.icon,
					onClose = props.onSnackbarDismissed,
				}),
			})
			else nil,
	})
end

return React.memo(GroupPageFrameView)