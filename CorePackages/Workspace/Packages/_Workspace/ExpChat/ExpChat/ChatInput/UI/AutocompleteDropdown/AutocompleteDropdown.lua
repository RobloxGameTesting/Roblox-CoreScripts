local ExpChat = script:FindFirstAncestor("ExpChat")
local TextChatService = game:GetService("TextChatService")
local parent = ExpChat.Parent
local React = require(parent.React)
local ExpChatShared = require(parent.ExpChatShared)
local Foundation = require(parent.Foundation)

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle

local List = require(parent.llama).List
local Dictionary = require(parent.llama).Dictionary

local Config = require(ExpChat.Config)
local AutocompleteEntry = require(script.Parent.AutocompleteEntry)
local AutocompleteEntryV2 = require(script.Parent.AutocompleteEntryV2)
local Constants = require(ExpChat.PresetChat.Constants)
local FFlagExpChatAutocompleteDropdownRedesign = require(ExpChat.Flags.FFlagExpChatAutocompleteDropdownRedesign)
local FFlagExpChatEmojiDropdownShowAnalytics = require(ExpChat.Flags.FFlagExpChatEmojiDropdownShowAnalytics)

local FFlagExpChatEmojiDropdownDismissAnalytics = require(ExpChat.Flags.FFlagExpChatEmojiDropdownDismissAnalytics)
local useEmojiDropdownDismissAnalytics = require(script.Parent.useEmojiDropdownDismissAnalytics)

local v = if FFlagExpChatAutocompleteDropdownRedesign then AutocompleteEntryV2 else AutocompleteEntry

local function AutoCompleteDropdown(props)
	local ref = React.useRef(nil)
	local tokens = if FFlagExpChatAutocompleteDropdownRedesign then Foundation.Hooks.useTokens() else nil

	local style = useStyle()
	local theme = style.Theme

	if FFlagExpChatEmojiDropdownShowAnalytics then
		local isChatInputBarVisible = props.activated
			and #props.results > 0
			and props.autocompleteType == "emojis"
			and props.isChatInputBarVisible ~= false

		React.useEffect(function()
			if isChatInputBarVisible then
				ExpChatShared.Analytics:TelemetryLogEvent(ExpChatShared.Analytics.ExpChatPresetActionConfig, {
					event_type = Constants.Analytics.EventTypes.Show,
					component = Constants.Analytics.Components.EmojiDropdown,
				}, Constants.Analytics.ExtendedStandardizedFields)
			end
		end, { isChatInputBarVisible })

		if FFlagExpChatEmojiDropdownDismissAnalytics then
			useEmojiDropdownDismissAnalytics(isChatInputBarVisible, props.results, props.chosenEmojiForAnalyticsRef)
		end
	end

	local callback = React.useCallback(function(p)
		local mapped = Dictionary.map(p, function(result, layoutOrder)
			return React.createElement(v, {
				result = result,
				query = if FFlagExpChatAutocompleteDropdownRedesign then props.query else nil,
				layoutOrder = layoutOrder,
				chatInputBarSettings = props.chatInputBarSettings,
				setTransparency = props.setTransparency,
				transparencyValue = props.transparencyValue,
				isDividerVisible = List.count(p) ~= layoutOrder,
				selectedIndex = props.selectedIndex,
				autocompleteType = props.autocompleteType,
				onAutocompleteDropdownHover = props.onAutocompleteDropdownHover,
				onAutocompleteSelected = props.onAutocompleteSelected,
			}), result
		end)

		mapped["$layout"] = React.createElement("UIListLayout", {
			Padding = if FFlagExpChatAutocompleteDropdownRedesign then UDim.new(0, tokens.Gap.XXSmall) else nil,
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		return mapped
	end)

	local function setCanvasPosition(): Vector2
		if ref.current then
			local current = props.autocompleteDropdownRef.current
			local v = current and current.AbsoluteSize.Y or Config.AutocompleteFrameDefaultSizeY
			if FFlagExpChatAutocompleteDropdownRedesign then
				v = ref.current.AbsoluteSize.Y
			end

			local v2 = props.chatInputBarSettings.TextSize + 16
			local sum = 0
			if
				current
				and current:FindFirstChild("ScrollBarFrame")
				and current.ScrollBarFrame:FindFirstChild("ScrollViewFrame")
				and current.ScrollBarFrame.ScrollViewFrame:FindFirstChild("ScrollView")
				and current.ScrollBarFrame.ScrollViewFrame.ScrollView:FindFirstChild("OffsetFrame")
			then
				local offsetFrame = current.ScrollBarFrame.ScrollViewFrame.ScrollView.OffsetFrame
				for _, child in ipairs(offsetFrame:GetChildren()) do
					if child.ClassName == "Frame" and child.LayoutOrder <= props.selectedIndex then
						sum += child.AbsoluteSize.Y
						if child.LayoutOrder == props.selectedIndex then
							v2 = child.AbsoluteSize.Y
						end
					end
				end
			end

			local y = ref.current.CanvasPosition.Y
			local sum2 = y + v
			local v3 = sum - v2
			if FFlagExpChatAutocompleteDropdownRedesign then
				local product = tokens.Gap.XXSmall * math.max(props.selectedIndex - 1, 0)
				v3 += product
				sum += product
			end

			local y2 = y

			if sum > sum2 then
				y2 = sum - v
			end

			if v3 < y then
				y2 = v3
			end
			return Vector2.new(0, y2)
		end

		return Vector2.new(0, 0)
	end

	local verticalAlignment
	local enabled = false
	local chatWindowConfiguration = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
	if chatWindowConfiguration then
		verticalAlignment = chatWindowConfiguration.VerticalAlignment
		enabled = chatWindowConfiguration.Enabled
	end
	local flag = verticalAlignment == Enum.VerticalAlignment.Top and not enabled

	local y = props.textBoxRef.current and props.textBoxRef.current.AbsoluteSize.Y + 20

	local chatWindow = props.autocompleteDropdownRef.current
		and props.autocompleteDropdownRef.current:FindFirstAncestor("appLayout")
		and props.autocompleteDropdownRef.current:FindFirstAncestor("appLayout"):FindFirstChild("chatWindow")
		or nil
	local udim, udim_2

	if FFlagExpChatAutocompleteDropdownRedesign then
		local len = math.min(#props.results, 3.5)
		local clamped = math.max(math.ceil(len) - 1, 0)
		udim = UDim2.new(
			1,
			0,
			0,
			2 * tokens.Padding.Small + len * tokens.Size.Size_1000 + clamped * tokens.Gap.XXSmall
		)

		local xSmall = tokens.Gap.XSmall
		udim_2 = UDim2.new(
			0,
			0,
			0,
			if flag then (y or 0) + xSmall else -xSmall
		)
	else
		udim = UDim2.new(
			0.95,
			0,
			0,
			#props.results > 3 and Config.AutocompleteFrameDefaultSizeY
				or #props.results * Config.AutocompleteEntryDefaultSizeY
		)

		udim_2 = UDim2.new(0, 0, 0, flag and y or 0)
	end

	return React.createElement("Frame", {
		AnchorPoint = flag and Vector2.new(0, 0) or Vector2.new(0, 1),
		BackgroundTransparency = 1,
		Size = udim,
		Position = udim_2,
		ZIndex = 2,
		Visible = props.activated and #props.results > 0,
		ref = props.autocompleteDropdownRef,
	}, {
		UISizeConstraint = React.createElement("UISizeConstraint", {
			MaxSize = Vector2.new(
				Config.ChatWindowMaxWidth,
				chatWindow and not flag and chatWindow.AbsoluteSize.Y or math.huge
			),
		}),
		ScrollBarFrame = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = props.setTransparency(0, props.transparencyValue),
			BackgroundColor3 = props.chatInputBarSettings.BackgroundColor3,
			ZIndex = 2,
		}, {
			Border = React.createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = if FFlagExpChatAutocompleteDropdownRedesign
					then tokens.Color.Stroke.Default.Color3
					else Config.ChatInputBarBorderColor3,
				Transparency = props.setTransparency(
					if FFlagExpChatAutocompleteDropdownRedesign then tokens.Color.Stroke.Default.Transparency else Config.ChatInputBarBorderTransparency,
					props.transparencyValue
				),
			}),
			Corner = React.createElement("UICorner", {
				CornerRadius = if FFlagExpChatAutocompleteDropdownRedesign
					then UDim.new(0, tokens.Radius.Large)
					else UDim.new(0, 3),
			}),
			ScrollViewFrame = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				ZIndex = 2,
			}, {
				UIPadding = if FFlagExpChatAutocompleteDropdownRedesign
					then React.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, tokens.Padding.Small),
						PaddingRight = UDim.new(0, tokens.Padding.Small),
						PaddingTop = UDim.new(0, tokens.Padding.Small),
						PaddingBottom = UDim.new(0, tokens.Padding.Small),
					})
					else nil,

				ScrollView = React.createElement("ScrollingFrame", {
					Size = if FFlagExpChatAutocompleteDropdownRedesign
						then UDim2.fromScale(1, 1)
						else UDim2.new(1, -4, 1, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = if FFlagExpChatAutocompleteDropdownRedesign
						then UDim2.new()
						else UDim2.new(0, 0, 0, #props.results * Config.AutocompleteEntryDefaultSizeY),
					CanvasPosition = setCanvasPosition(),
					BackgroundTransparency = 1,
					ScrollBarImageColor3 = theme.UIEmphasis.Color,
					ScrollBarImageTransparency = props.setTransparency(0, props.transparencyValue),
					BorderSizePixel = 0,
					ScrollBarThickness = 4,
					VerticalScrollBarInset = if FFlagExpChatAutocompleteDropdownRedesign
						then Enum.ScrollBarInset.ScrollBar
						else Enum.ScrollBarInset.Always,
					ClipsDescendants = if FFlagExpChatAutocompleteDropdownRedesign then true else false,
					Selectable = false,
					ZIndex = 2,
					ref = ref,
				}, {
					OffsetFrame = React.createElement("Frame", {
						AutomaticSize = if FFlagExpChatAutocompleteDropdownRedesign then Enum.AutomaticSize.Y else nil,
						Size = if FFlagExpChatAutocompleteDropdownRedesign
							then UDim2.fromScale(1, 0)
							else UDim2.new(1, 8, 1, 0),
						BackgroundTransparency = 1,
					}, callback(props.results)),
				}),
			}),
		}),
	})
end

return React.memo(AutoCompleteDropdown)