local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle

local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local FriendCountLabel = require(script.Parent.FriendCountLabel)
local MemberEntry = require(script.Parent.MemberEntry)
local GetSelectedUsersStore = require(AppChat.Stores.GetSelectedUsersStore)

local function SelectedMembersBar(props)
	local style = useStyle()
	local ref = React.useRef(nil)

	local selectedUsersStore = GetSelectedUsersStore(false)
	local signalState = useSignalState(selectedUsersStore.getMaxSize())

	local children = React.useMemo(function()
		local children = {}
		for i = 1, signalState do
			local text = `user-{i}`
			children[text] = React.createElement(MemberEntry, {
				index = i,
				style = style,
			})
		end
		return children
	end, { signalState })

	React.useEffect(function()
		if ref.current then
			ref.current.ScrollBarThickness = 0
			ref.current.Selectable = false
		end
	end, { ref })

	return React.createElement(Foundation.View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row size-full-0 auto-y flex-y-fill padding-x-small gap-medium",
	}, {
		FriendCountContainer = React.createElement(
			Foundation.View,
			{ tag = "auto-xy padding-y-small", LayoutOrder = 1 },
			{
				FriendCount = React.createElement(FriendCountLabel),
			}
		),
		UserScrollBar = React.createElement(
			Foundation.ScrollView,
			{
				tag = "fill auto-y",
				LayoutOrder = 2,
				scroll = {
					scrollBarVisibility = Foundation.Enums.ScrollBarVisibility.None,
					ScrollingDirection = Enum.ScrollingDirection.X,
					AutomaticCanvasSize = Enum.AutomaticSize.XY,
				},
				scrollingFrameRef = ref,
			},
			React.createElement(
				Foundation.View,
				{ tag = "row size-full padding-x-xsmall gap-medium align-y-center" },
				children
			)
		),
	})
end

return React.memo(SelectedMembersBar)