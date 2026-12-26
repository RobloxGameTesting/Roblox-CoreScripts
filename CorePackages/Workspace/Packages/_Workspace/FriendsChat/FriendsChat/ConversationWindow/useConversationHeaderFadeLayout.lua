local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)

local ConversationHeaderFadeLayout = require(script.Parent.ConversationHeaderFadeLayout)
local getMessageFadeSequence = require(script.Parent.getMessageFadeSequence)

local function useConversationHeaderFadeLayout(p)
	local transparencyValue = p.transparencyValue
	local conversationId = p.conversationId

	local headerHeight, setHeaderHeight = React.useBinding(0)
	local state, setState = React.useBinding(0)
	local viewportHeight, setViewportHeight = React.useBinding(0)

	local onHeaderAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setHeaderHeight(guiObject.AbsoluteSize.Y)
	end, {})
	local onMessageViewportAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setViewportHeight(guiObject.AbsoluteSize.Y)
	end, {})
	local onMessageCanvasPositionChanged = React.useCallback(function(vector2: Vector2, max: number)
		setState(math.clamp(vector2.Y, 0, max))
	end, {})

	local headerOverlapPadding = React.useMemo(function()
		return ConversationHeaderFadeLayout.getHeaderOverlapPadding(headerHeight)
	end, { headerHeight })
	local headerVisibleHeight = React.useMemo(function()
		return ConversationHeaderFadeLayout.getHeaderVisibleHeight(headerHeight, transparencyValue)
	end, { headerHeight, transparencyValue })
	local contentTopPadding = React.useMemo(function()
		return ConversationHeaderFadeLayout.getContentTopPadding(headerHeight, headerVisibleHeight, state)
	end, { headerHeight, headerVisibleHeight, state })
	local messageFadeSequence = React.useMemo(function()
		return React.joinBindings({
			headerHeight = headerHeight,
			headerVisibleHeight = headerVisibleHeight,
			viewportHeight = viewportHeight,
		}):map(function(data)
			local v
			if data.headerHeight > 0 then
				v = data.headerVisibleHeight / data.headerHeight
			else
				v = 0
			end

			return getMessageFadeSequence(data.headerHeight, data.viewportHeight, v)
		end)
	end, { headerHeight, headerVisibleHeight, viewportHeight })
	local headerInteractable = React.useMemo(function()
		return ConversationHeaderFadeLayout.getHeaderInteractable(transparencyValue)
	end, { transparencyValue })

	React.useEffect(function()
		setState(0)
	end, { conversationId })

	return {
		onHeaderAbsoluteSizeChanged = onHeaderAbsoluteSizeChanged,
		onMessageViewportAbsoluteSizeChanged = onMessageViewportAbsoluteSizeChanged,
		onMessageCanvasPositionChanged = onMessageCanvasPositionChanged,
		headerHeight = headerHeight,
		headerLayoutPadding = headerOverlapPadding,
		headerVisibleHeight = headerVisibleHeight,
		contentTopPadding = contentTopPadding,
		messageFadeSequence = messageFadeSequence,
		headerInteractable = headerInteractable,
	}
end

return useConversationHeaderFadeLayout