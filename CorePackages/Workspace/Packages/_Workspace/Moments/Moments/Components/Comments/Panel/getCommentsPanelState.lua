local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)
local CommentCollectionTypes = require(Moments.Components.Comments.GetCommentCollectionStore.CommentCollectionTypes)

local LoadStatus = CommentCollectionTypes.LoadStatus

local errorCodeSet = {
	MomentUnavailable = true,
	MomentNotFound = true,
	MomentNotVisible = true,
	ViewerNotEligibleToRead = true,
}

local errorCodeSet2 = {
	CommentsDisabledByCreator = true,
	MomentUnavailable = true,
	MomentNotFound = true,
	MomentNotVisible = true,
	ViewerNotEligibleToRead = true,
	ViewerNotEligibleToWrite = true,
}

local function getCommentsPanelState(data, data2)
	local errorCode = data2.errorCode
	local isReadOnly = data ~= nil and data.viewerCanWrite == false or errorCode == "ViewerNotEligibleToWrite"
	local isSuccess = data2.initialLoadStatus == LoadStatus.Success
	local canCompose = not isReadOnly
		and (data == nil or data.creatorEnabled and data.viewerCanRead)
		and (errorCode == nil or errorCodeSet2[errorCode] ~= true)
	local contentState
	local shouldClose = false
	local canRetryInitial = false

	if
		not isSuccess and data ~= nil and data.viewerCanRead == false
		or errorCode ~= nil and errorCodeSet[errorCode] == true
	then
		contentState = "unavailable"
		shouldClose = true
	elseif errorCode == "CommentsDisabledByCreator" then
		contentState = "disabled"
		isReadOnly = false
	elseif not isSuccess and data ~= nil and data.creatorEnabled == false then
		contentState = "disabled"
		isReadOnly = false
	elseif data == nil and data2.initialLoadStatus ~= LoadStatus.Failed and not isSuccess then
		contentState = "loading"
	elseif
		#data2.orderedCommentIds > 0
		or data2.pendingSubmission ~= nil and data2.initialLoadStatus ~= LoadStatus.Failed
	then
		contentState = "list"
	elseif data2.loadMoreStatus == LoadStatus.Failed then
		contentState = "unavailable"
		canRetryInitial = true
	elseif isSuccess then
		contentState = data2.hasMore and "loading" or "empty"
	elseif data2.initialLoadStatus == LoadStatus.Failed then
		contentState = "unavailable"
		canRetryInitial = true
	else
		contentState = "loading"
	end

	return {
		contentState = contentState,
		isReadOnly = isReadOnly,
		shouldClose = shouldClose,
		canRetryInitial = canRetryInitial,
		canCompose = canCompose,
	}
end

return getCommentsPanelState