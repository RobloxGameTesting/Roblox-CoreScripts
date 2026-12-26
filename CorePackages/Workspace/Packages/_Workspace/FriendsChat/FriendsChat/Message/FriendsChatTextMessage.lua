local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local getTextBoundsAsync = Foundation.Utility.getTextBoundsAsync
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local getMessageTextSize = require(parent.ChatUIPrimitives).Utils.getMessageTextSize

local useFinishChatWindowMessageRenderIntervals = require(parent.ChatUIPrimitives).Hooks.useFinishChatWindowMessageRenderIntervals

local useMessageDisplayStore = require(script.Parent.MessageDisplayStore.useMessageDisplayStore)
local FFlagFriendsChatMessageSendPerfTracking = require(FriendsChat.Flags.FFlagFriendsChatMessageSendPerfTracking)
local FFlagFriendsChatLazyMountMessageSkeleton = require(FriendsChat.Flags.FFlagFriendsChatLazyMountMessageSkeleton)

local function fadeTransparency(textStrokeTransparency: number, p: number): number -- 1 equivalent call inferred from this helper
	return textStrokeTransparency + p * (1 - textStrokeTransparency)
end

local function isSystemDisplay(token): boolean -- 1 equivalent call inferred from this helper
	return token ~= nil and token.displayStyle == "system"
end

local function displayWantsSkeleton(p): boolean -- 2 equivalent calls inferred from this helper
	return p ~= nil and (p.skeletonWidth == "prefix" or p.skeletonWidth == "full")
end

local function FriendsChatTextMessage(props)
	local tokens = Foundation.Hooks.useTokens()

	local chatWindowSettings = props.chatWindowSettings
	local fontFace = if chatWindowSettings then chatWindowSettings.FontFace else nil

	local fontFace2 = normalizeFontFace(fontFace or tokens.Typography.BodySmall.Font)
	local font = Font.new(fontFace2.Family, Enum.FontWeight.SemiBold, fontFace2.Style)

	local messageTextSize = getMessageTextSize(chatWindowSettings, props.isSpatialUIEnabled)
	local textSize = messageTextSize or tokens.Typography.BodySmall.FontSize
	local clamped = math.max(1, textSize - 2)

	local color
	if chatWindowSettings and chatWindowSettings.TextColor3 then
		color = chatWindowSettings.TextColor3
	else
		color = tokens.Color.Content.Default.Color3
	end
	local color3 = tokens.Color.Content.Muted.Color3
	local textStrokeColor3 = if chatWindowSettings then chatWindowSettings.TextStrokeColor3 else nil
	local textStrokeTransparency = if chatWindowSettings and chatWindowSettings.TextStrokeTransparency
		then chatWindowSettings.TextStrokeTransparency
		else 1

	local textTransparency = props.textTransparency or React.createBinding(0)

	local getDisplayId = props.getDisplayId
	local getDisplayFromId = props.getDisplayFromId
	local localize = props.localize
	local result = React.useMemo(function()
		return { systemTextSize = clamped, localize = localize }
	end, { clamped, localize })
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return getDisplayFromId(getDisplayId(p), p, result)
		end)
	end, { getDisplayId, getDisplayFromId, result })

	local display = SignalsReact.useSignalBinding(computed)
	local layoutOrder = SignalsReact.useSignalBinding(props.getLayoutOrder)

	local getMessageIdFromDisplayId = props.getMessageIdFromDisplayId
	local callback = React.useCallback(function()
		if FFlagFriendsChatMessageSendPerfTracking and getMessageIdFromDisplayId then
			return getMessageIdFromDisplayId(getDisplayId(false))
		end
		return getDisplayId(false)
	end, { getDisplayId, getMessageIdFromDisplayId })
	local finishChatWindowMessageRenderIntervals = useFinishChatWindowMessageRenderIntervals(callback)
	local ref = React.useRef(nil)
	local callback2 = React.useCallback(function(guiObject)
		if guiObject and guiObject.Text and guiObject.Text ~= "" then
			finishChatWindowMessageRenderIntervals()
		end
	end, { finishChatWindowMessageRenderIntervals })

	React.useEffect(function()
		if not FFlagFriendsChatMessageSendPerfTracking then
			return
		end
		local current = ref.current
		if current ~= nil and current.Text ~= "" then
			finishChatWindowMessageRenderIntervals()
		end
	end, { finishChatWindowMessageRenderIntervals })

	local udim = React.useMemo(function(): UDim2
		local xOffset = math.floor(textSize * 3 / 2)
		return UDim2.fromOffset(xOffset, textSize)
	end, { textSize })

	local placeholder, setPlaceholder = React.useBinding(udim)

	React.useEffect(function()
		setPlaceholder(udim)
	end, { udim })

	React.useEffect(function()
		local flag = false
		task.spawn(function()
			local textBoundsAsync = getTextBoundsAsync("          ", fontFace2, textSize)
			if flag or textBoundsAsync == nil then
				return
			end
			setPlaceholder(UDim2.fromOffset(textBoundsAsync.X, textBoundsAsync.Y))
		end)
		return function()
			flag = true
		end
	end, { fontFace2, textSize })

	local text = display:map(function(value)
		if value == nil then
			return ""
		end
		if value.skeletonWidth == "prefix" then
			return `          {value.content}`
		end

		return value.content
	end)

	local v = {
		font = fontFace2,
		textSize = textSize,
		textColor = color,
	}
	local v2 = {
		font = font,
		textSize = clamped,
		textColor = color3,
	}
	local mapped = display:map(function(value)
		if isSystemDisplay(value) then -- inferred equivalent call
			return v2
		end
		return v
	end)

	local fontFace3 = mapped:map(function(value)
		return value.font
	end)

	local textSize2 = mapped:map(function(value)
		return value.textSize
	end)

	local textColor = mapped:map(function(value)
		return value.textColor
	end)

	local textTransparencyMapped = textTransparency:map(function(value)
		return fadeTransparency(textStrokeTransparency, value) -- inferred equivalent call
	end)

	local visible = React.joinBindings({
		display = display,
		textTransparency = textTransparency,
	}):map(function(value)
		if value.textTransparency >= 0.9 then
			return false
		end
		return displayWantsSkeleton(value.display) -- inferred equivalent call
	end)

	local size = React.joinBindings({
		display = display,
		placeholder = placeholder,
	}):map(function(value)
		local display = value.display
		if display ~= nil and display.skeletonWidth == "full" then
			return UDim2.new(1, 0, 0, value.placeholder.Y.Offset)
		end
		return value.placeholder
	end)

	local displayVisible = display:map(function(value)
		return value ~= nil
	end)

	local signalState = true
	if FFlagFriendsChatLazyMountMessageSkeleton then
		local computed2 = React.useMemo(function()
			return Signals.createComputed(function(p)
				return displayWantsSkeleton(computed(p)) -- inferred equivalent call
			end)
		end, { computed })
		signalState = SignalsReact.useSignalState(computed2)
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		LayoutOrder = layoutOrder,
		Visible = displayVisible,
		ref = props.guiObjectRef,
	}, {
		body = React.createElement("TextLabel", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			FontFace = fontFace3,
			TextSize = textSize2,
			TextColor3 = textColor,
			TextStrokeColor3 = textStrokeColor3,
			TextStrokeTransparency = textTransparencyMapped,
			TextTransparency = textTransparency,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			RichText = true,
			Text = text,
			ref = ref,
			[React.Change.Text] = callback2,
		}, {
			stroke = React.createElement("UIStroke", {
				Color = textStrokeColor3 or Color3.fromRGB(0, 0, 0),
				Thickness = tokens.Stroke.Thin,
				Transparency = textTransparencyMapped,
			}),
		}),
		skeleton = if signalState
			then React.createElement(Foundation.Skeleton, {
				Size = size,
				Position = UDim2.fromOffset(0, 0),
				AnchorPoint = Vector2.new(0, 0),
				Visible = visible,
			})
			else nil,
	})
end

return React.memo(FriendsChatTextMessage)