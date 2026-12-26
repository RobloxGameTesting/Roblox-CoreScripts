local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local DialogSize = Foundation.Enums.DialogSize
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View
local useComposedRef = ReactUtils.useComposedRef
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local CommentsComposerContainer = require(Moments.Components.Comments.Composer.CommentsComposerContainer)

local CommentsPanelBodyContainer = require(Moments.Components.Comments.Panel.CommentsPanelBody.CommentsPanelBodyContainer)
local SheetShim = require(Moments.Components.SheetShim)
local CommentsSheetSnapPoints = require(script.Parent.CommentsSheetSnapPoints)
local FFlagMomentsCommentsSheetFocusNavigation = require(Moments.Flags.FFlagMomentsCommentsSheetFocusNavigation)
local FFlagMomentsCommentsAttachSheetScroller = require(Moments.Flags.FFlagMomentsCommentsAttachSheetScroller)

local function sizeContentForList(p)
	if p ~= nil then
		p.AutomaticSize = Enum.AutomaticSize.None
	end
end

local function sizeContentToFit(p)
	if p ~= nil then
		p.AutomaticSize = Enum.AutomaticSize.Y
	end
end

local function useTopSnapPointReporter(onSnapPointChanged)
	local ref = React.useRef(nil)
	return React.useCallback(function(scrollingFrame)
		if ref.current ~= nil then
			ref.current:Disconnect()
			ref.current = nil
		end
		if scrollingFrame ~= nil then
			ref.current = scrollingFrame:GetPropertyChangedSignal("ScrollingEnabled"):Connect(function()
				if scrollingFrame.ScrollingEnabled then
					local len = #CommentsSheetSnapPoints
					onSnapPointChanged(CommentsSheetSnapPoints[len], len)
				end
			end)
		end
	end, { onSnapPointChanged })
end

local function CommentsSheetView(props)
	local topSnapPointReporter = useTopSnapPointReporter(props.onSnapPointChanged)

	local composedRef = useComposedRef(props.scrollingFrameRef, topSnapPointReporter)
	local scrollingFrameRef = useComposedRef(
		composedRef,
		if FFlagMomentsCommentsAttachSheetScroller then props.onScrollingFrameChanged elseif props.isListDisplayed then sizeContentForList else sizeContentToFit
	)

	local ref
	if FFlagMomentsCommentsSheetFocusNavigation then
		ref = useFocusRoot({
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
			isFocusable = props.isOpen,
		})
	end

	return React.createElement(SheetShim.Root, {
		isOpen = props.isOpen,
		onClose = props.onClose,
		onSnapPointChanged = props.onSnapPointChanged,
		onContentInsetChanged = props.onContentInsetChanged,
		hideBackdrop = true,

		size = DialogSize.Medium,
		snapPoints = CommentsSheetSnapPoints,
		testId = "moments-comments-sheet",
		ref = ref,
	}, {
		Header = React.createElement(
			Sheet.Header,
			{ hasCloseAffordance = true },
			{
				Title = React.createElement(Text, {
					Text = props.title,
					tag = "auto-xy text-heading-small content-emphasis",
				}),
			}
		),

		Content = React.createElement(Sheet.Content, {
			scrollingFrameRef = scrollingFrameRef,
			isContentFullBleed = if FFlagMomentsCommentsAttachSheetScroller then props.isListDisplayed else nil,
		}, {
			ContentSlot = React.createElement(View, {
				tag = {
					["size-full"] = not FFlagMomentsCommentsAttachSheetScroller and props.isListDisplayed,
					["size-full-0 auto-y"] = FFlagMomentsCommentsAttachSheetScroller or not props.isListDisplayed,
				},
				testId = "moments-comments-content-slot",
			}, {
				PanelBody = React.createElement(CommentsPanelBodyContainer, props.panelBodyProps),
			}),
		}),

		Actions = React.createElement(Sheet.Actions, { ref = props.actionsRef }, {
			ComposerSlot = React.createElement(
				View,
				{ tag = "size-full-0 auto-y", testId = "moments-comments-composer-slot" },
				{
					Composer = if props.composerProps ~= nil
						then React.createElement(CommentsComposerContainer, props.composerProps)
						else nil,
				}
			),
		}),
	})
end

return CommentsSheetView