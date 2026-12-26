local TrustedFriendCandidates = script:FindFirstAncestor("TrustedFriendCandidates")
local parent = TrustedFriendCandidates.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UserList = require(parent.UserList)
local useImpressionsTagger = require(parent.Impressions).useImpressionsTagger

local useTrustedFriendCandidateRowViewModel = require(script.Parent.useTrustedFriendCandidateRowViewModel)

local View = Foundation.View

local function TrustedFriendCandidateRow(props)
	local trustedFriendCandidateRowViewModel = useTrustedFriendCandidateRowViewModel(props)
	local ref = React.useRef(nil)

	useImpressionsTagger(ref, props.impressionsTag, props.absolutePosition)

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		ref = ref,
	}, {
		Row = props.createRow(trustedFriendCandidateRowViewModel),
	})
end

return TrustedFriendCandidateRow