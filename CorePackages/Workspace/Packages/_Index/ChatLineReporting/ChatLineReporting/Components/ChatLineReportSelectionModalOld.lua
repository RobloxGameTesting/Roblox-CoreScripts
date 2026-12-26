local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local parent = ChatLineReporting.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local UIBlox = require(parent.UIBlox)
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Constants = require(ChatLineReporting.Common.Constants)
local ChatLineReportInfo = require(ChatLineReporting.Components.ChatLineReportInfo)
local ChatLineReportModalWindow = require(ChatLineReporting.Components.ChatLineReportModalWindow)
local ChatLineReportSelectableLine = require(ChatLineReporting.Components.ChatLineReportSelectableLine)
local isSystemMessage = require(ChatLineReporting.Common.isSystemMessage)

local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Foundation = require(parent.Foundation)
local Empty = Foundation.Empty
local RadioGroup = Foundation.RadioGroup
local ScrollView = Foundation.ScrollView
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility

local function createChildren(messages, _, localizedText, scrollViewSizeX)
	local children = {}

	local result = {}
	local count = -1

	for value, message in pairs(messages) do
		if not isSystemMessage(message) then
			count += 1
			result[value] = count

			table.insert(
				children,
				React.createElement(RadioGroup.Item, {
					value = value,
					label = React.createElement(ChatLineReportSelectableLine, {
						message = message,
						localizedText = localizedText,
						scrollViewSizeX = scrollViewSizeX,
					}),
				})
			)
		end
	end

	return children, result
end

local function useAbsoluteSizeListener(current, p)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(current)
	ref2.current = current

	return React.useCallback(function(current)
		if p then
			p.current = current
		end
		if ref.current then
			ref.current:Disconnect()
			ref.current = nil
		end
		if current then
			ref.current = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				ref2.current(current)
			end)
		end
	end, {})
end

local function ChatLineReportSelectionModalOld(props)
	local visible, setVisible = React.useState(false)
	local state, setState = React.useState(0)
	local ref = React.useRef(nil)
	local state2, setState2 = React.useState(0)
	local ref2 = React.useRef(nil)
	local localization = useLocalization(Constants.ChatLineLocalizationKeys)

	local children, selected_chat_line_indexes = createChildren(
		props.messages,
		props.setSelectedMessage,
		localization,
		state2
	)
	local empty = Cryo.isEmpty(children)

	local layerCollector = useLayerCollector()
	local absoluteSize = layerCollector.absoluteSize

	local ref3 = useAbsoluteSizeListener(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end)
	local ref4 = useAbsoluteSizeListener(function(guiObject)
		setState2(guiObject.AbsoluteSize.X)
	end, ref)

	React.useEffect(function()
		if ref.current then
			local scrollingFrame = ref.current:FindFirstChildWhichIsA("ScrollingFrame", true)
			if scrollingFrame then
				ref2.current = scrollingFrame
				ref2.current.CanvasPosition = Vector2.new(0, Constants.SelectionModalCanvasPositionTopPadding)
				ref2.current.Selectable = false
			end
		end
	end, { ref.current })

	local onInfoClicked = React.useCallback(function()
		setVisible(not visible)
	end, { visible, setVisible })

	return React.createElement(ChatLineReportModalWindow, {
		screenSize = Vector2.new(absoluteSize.X, absoluteSize.Y - layerCollector.insets.top),
		position = UDim2.new(0.5, 0, 0, layerCollector.insets.top + Constants.SelectionModalPositionOffset),
		anchorPoint = Vector2.new(0.5, 0),
		title = localization.ChatSelectionModalTitle,
		onCloseClicked = props.onBack,
		onInfoClicked = onInfoClicked,
		buttonStackProps = {
			buttons = {
				{
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = props.onContinue,
						text = localization.ChatSelectionModalButton,
						isDisabled = empty or props.selectedMessage == nil,
					},
				},
			},
		},
	}, {
		infoView = React.createElement(ChatLineReportInfo, { visible = visible }),
		messageView = if empty
			then React.createElement(Empty, {})
			else React.createElement(ScrollView, {
				Size = UDim2.new(
					1,
					0,
					0,
					math.min(
						absoluteSize.Y - layerCollector.insets.top - Constants.SelectionModalScreenSizeOffset,
						state + Constants.SelectionModalRadioGroupOffset,
						if props.maxContentHeight then props.maxContentHeight else math.huge
					)
				),

				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.new(1, 0, 0, 0),
					scrollBarVisibility = ScrollBarVisibility.Always,
					ScrollingDirection = Enum.ScrollingDirection.Y,
				},
				ref = ref4,
				LayoutOrder = 1,
			}, {
				UIPadding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, 12),
					PaddingBottom = UDim.new(0, 12),
				}),
				RadioGroup = React.createElement(RadioGroup.Root, {
					onValueChanged = function(key)
						props.setSelectedMessage(props.messages[key])
						props.analyticsDispatch({
							type = Constants.AnalyticsActions.SetChatLineSelected,
							selected_chat_line_index = selected_chat_line_indexes[key],
						})
					end,
					ref = ref3,
				}, children),
			}),
	})
end

return ChatLineReportSelectionModalOld