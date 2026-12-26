local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local GetBugBashReportStore = require(FriendsCalling.Stores.GetBugBashReportStore)

local IconButton = Foundation.IconButton
local IconName = Foundation.Enums.IconName
local InputSize = Foundation.Enums.InputSize

local function BugBashReportButton(props)
	local open = GetBugBashReportStore(false).open

	return React.createElement(IconButton, {
		icon = IconName.Bug,
		isCircular = true,
		size = props.size or InputSize.Medium,
		onActivated = open,
		testId = props.testId or "friends-calling-bug-bash-open",
		LayoutOrder = props.LayoutOrder,
	})
end

return BugBashReportButton