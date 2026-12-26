local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SocialLibraries = require(AppChat.SocialLibraries)

local Roact = require(parent.Roact)
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Text = require(parent.AppCommonLib).Text
local memoize = require(parent.AppCommonLib).memoize

local TextButton = UIBlox.App.Button.TextButton
local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.Constant.IconSize
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel

local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigationService = ReactFocusNavigation.FocusNavigationService
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local CoreGui = ReactFocusNavigation.EngineInterface.CoreGui

local withSelectionCursorProvider = UIBlox.App.SelectionImage.withSelectionCursorProvider
local CursorKind = UIBlox.App.SelectionImage.CursorKind

local CallbackInputBox = SocialLibraries.Components.CallbackInputBox

local iconscommonsearch = Images["icons/common/search"]
local iconsactionseditclear_small = Images["icons/actions/edit/clear_small"]

local v = {
	Image = Images["squircles/fill"],
	SliceCenter = Rect.new(8, 8, 9, 9),
}

local SearchTopBar = Roact.PureComponent:extend("SearchTopBar")
SearchTopBar.defaultProps = {
	cancelText = "CancelPlaceholder",
	searchPlaceholderText = "PlaceholderText",
	initialInputText = nil,
	filterBoxPaddingTop = 6,
	filterBoxPaddingBottom = 6,
	filterBoxPaddingLeft = 0,
	filterBoxPaddingRight = 0,
	captureFocusOnMount = false,

	resetOnMount = function() end,
	cancelCallback = nil,
	shouldShowCancel = true,
	textChangedCallback = nil,
	LayoutOrder = 1,
	onSelectCallback = function() end,
	containerRef = nil,
	inputBoxRef = nil,
	focusNavigationEventHandlerRef = nil,
}

function SearchTopBar:init()
	self.focusNavigationService = self.props.focusNavigationService
	self.inputBoxRef = self.props.inputBoxRef or Roact.createRef()
	self.containerRef = self.props.containerRef or Roact.createRef()
	self.props.onSelectCallback()

	function self.focusInputBox()
		if self.inputBoxRef and self.inputBoxRef.current then
			self.inputBoxRef.current:CaptureFocus()
		end
	end

	self.getTextWidth = memoize(function(p, p2, p3)
		return Text.GetTextWidth(p, p2, p3)
	end)
end

function SearchTopBar:didMount()
	if
		self.props.captureFocusOnMount
		and self.containerRef.current
		and self.focusNavigationService
		and self.focusNavigationService.focusedGuiObject:getValue() ~= nil
	then
		self.focusNavigationService:focusGuiObject(self.containerRef.current)
	end

	if self.inputBoxRef.current then
		self.inputBoxRef.current.Selectable = false
	end
	self.props.resetOnMount()
end
function SearchTopBar:willUnmount()
	if self.focusNavigationService then
		self.focusNavigationService:teardown()
	end
end

function SearchTopBar:render()
	local function textChangedCallback(list)
		if not (list and #list > 0) and self.focusNavigationService and self.inputBoxRef.current then
			if self.focusNavigationService.focusedGuiObject:getValue() ~= nil then
				self.focusNavigationService:focusGuiObject(self.containerRef.current)
				self.focusInputBox()
			else
				self.focusNavigationService:focusGuiObject(self.inputBoxRef.current)
			end
		end

		if self.props.textChangedCallback then
			self.props.textChangedCallback(list)
		end
	end

	return UIBlox.Style.withStyle(function(props)
		local cancelText = self.props.cancelText

		local header2 = props.Font.Header2
		local product = props.Font.BaseSize * header2.RelativeSize
		local textWidth = self.getTextWidth(cancelText, header2.Font, product)

		local left = Enum.HorizontalAlignment.Left

		local udim = UDim.new(0, 4)

		local udim_2 = UDim2.new(1, 0, 1, 0)

		if self.props.shouldShowCancel then
			udim_2 = UDim2.new(1, -textWidth - 12, 1, 0)
		end

		local body = props.Font.Body
		local inputTextSize = props.Font.BaseSize * body.RelativeSize

		return Roact.createElement("Frame", {
			BackgroundTransparency = props.Tokens.Color.None.Transparency,
			BackgroundColor3 = props.Theme.BackgroundDefault.Color,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
			LayoutOrder = self.props.LayoutOrder,
			[Roact.Ref] = self.props.focusNavigationEventHandlerRef,
		}, {
			layout = Roact.createElement("UIListLayout", {
				VerticalAlignment = Enum.VerticalAlignment.Center,
				HorizontalAlignment = left,
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = udim,
			}),

			padding = Roact.createElement("UIPadding", {
				PaddingTop = UDim.new(0, self.props.filterBoxPaddingTop),
				PaddingBottom = UDim.new(0, self.props.filterBoxPaddingBottom),
				PaddingLeft = UDim.new(0, self.props.filterBoxPaddingLeft),
				PaddingRight = UDim.new(0, self.props.filterBoxPaddingRight),
			}),

			cancel = if self.props.shouldShowCancel
				then Roact.createElement(TextButton, {
					text = cancelText,
					layoutOrder = 2,
					onActivated = self.props.cancelCallback,
				})
				else nil,

			filterBoxContainer = withSelectionCursorProvider(function(callback)
				return Roact.createElement(Foundation.View, {
					Size = udim_2,
					LayoutOrder = 1,
					selection = {
						Selectable = true,
						SelectionImageObject = callback(CursorKind.RoundedRect),
					},

					onActivated = self.focusInputBox,
					ref = self.containerRef,
				}, {
					filterBoxBackground = Roact.createElement(
						ImageSetLabel,
						{
							Size = UDim2.fromScale(1, 1),

							Image = v.Image,
							ImageColor3 = props.Theme.UIDefault.Color,
							ImageTransparency = props.Theme.UIDefault.Transparency,
							ScaleType = Enum.ScaleType.Slice,
							SliceCenter = v.SliceCenter,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							Selectable = false,
						},
						{
							layout = Roact.createElement("UIListLayout", {
								VerticalAlignment = Enum.VerticalAlignment.Center,
								HorizontalAlignment = Enum.HorizontalAlignment.Left,
								FillDirection = Enum.FillDirection.Horizontal,
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = UDim.new(0, 4),
							}),

							padding = Roact.createElement("UIPadding", {
								PaddingLeft = UDim.new(0, 12),
								PaddingRight = UDim.new(0, 12),
							}),

							filterBoxIcon = Roact.createElement(ImageSetLabel, {
								BackgroundTransparency = 1,
								Size = UDim2.new(0, IconSize.Small, 0, IconSize.Small),
								Image = iconscommonsearch,
								ImageColor3 = props.Theme.IconEmphasis.Color,
								ImageTransparency = props.Theme.IconEmphasis.Transparency,
								LayoutOrder = 1,
							}),

							filterBoxContainer = Roact.createElement("Frame", {
								BackgroundTransparency = 1,
								Size = UDim2.new(1, -(IconSize.Small + 4), 1, 0),
								LayoutOrder = 2,
							}, {
								filterBox = Roact.createElement(CallbackInputBox, {
									initialInputText = self.props.initialInputText,
									inputTextColor3 = props.Theme.TextEmphasis.Color,
									inputTextFont = props.Tokens.Typography.BodyLarge.Font,
									inputTextSize = inputTextSize,
									inputTextTransparency = props.Theme.TextEmphasis.Transparency,
									inputTextXAlignment = Enum.TextXAlignment.Left,

									placeholderText = self.props.searchPlaceholderText,
									placeholderTextColor3 = props.Theme.TextDefault.Color,
									placeholderTextTransparency = props.Theme.TextDefault.Transparency,

									captureFocusOnMount = self.props.captureFocusOnMount,

									clearIcon = iconsactionseditclear_small,
									clearIconColor3 = props.Theme.IconEmphasis.Color,
									clearIconTransparency = props.Theme.IconEmphasis.Transparency,
									clearButtonSize = IconSize.Small,
									clearButtonDisabled = false,

									textChangedCallback = textChangedCallback,
									onSelectCallback = self.props.onSelectCallback,

									inputBoxRef = self.inputBoxRef,
									clearButtonSelectionImageObject = callback(CursorKind.RoundedRect),
								}),
							}),
						}
					),
				})
			end),
		})
	end)
end

function FocusableSearchTopBar(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local focusNavigationService = FocusNavigationService.new(CoreGui)
	local cancelCallback = props.cancelCallback

	local focusNavigationEventHandlerRef = ReactFocusNavigation.useEventHandler(
		FocusNavigationEventNameEnum.NavigateBack,
		function(object)
			if
				object.eventData
				and focusNavigationService.focusedGuiObject:getValue() == ref.current
				and object.eventData.KeyCode ~= Enum.KeyCode.None
			then
				object:cancel()
				if cancelCallback then
					cancelCallback()
				end
			end
		end,
		"Bubble",
		nil
	)

	return Roact.createElement(
		SearchTopBar,
		Cryo.Dictionary.join({
			inputBoxRef = ref2,
			containerRef = ref,
			focusNavigationEventHandlerRef = focusNavigationEventHandlerRef,
			focusNavigationService = focusNavigationService,
		}, props)
	)
end

return FocusableSearchTopBar