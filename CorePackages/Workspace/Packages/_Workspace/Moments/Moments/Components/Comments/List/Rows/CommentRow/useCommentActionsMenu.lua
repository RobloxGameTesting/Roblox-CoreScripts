local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local CommentRowView = require(script.Parent.CommentRowView)

local useLocalization = Localization.Hooks.useLocalization

local options = {
	report = "Feature.Moments.Action.Report",
	block = "Feature.Moments.Action.Block",
	delete = "Feature.Moments.Action.Delete",
}

local function useCommentActionsMenu(data)
	local localization = useLocalization(options)
	local report = localization.report
	local block = localization.block
	local delete = localization.delete

	local state, setState = React.useState(nil)
	local state2, setState2 = React.useState(nil)
	local commentId = data.commentId

	React.useLayoutEffect(function()
		setState(nil)
		setState2(nil)
	end, { commentId })
	local authorUserId = data.authorUserId
	local onReportComment = data.onReportComment
	local onBlockCommentAuthor = data.onBlockCommentAuthor
	local onDeleteComment = data.onDeleteComment
	local flag = not data.isAuthoredByViewer and authorUserId ~= nil and onReportComment ~= nil
	local flag2 = not data.isAuthoredByViewer and authorUserId ~= nil and onBlockCommentAuthor ~= nil
	local v = data.isAuthoredByViewer and onDeleteComment ~= nil

	local openMenu = React.useCallback(function()
		setState(commentId)
	end, { commentId })
	local closeMenu = React.useCallback(function()
		setState(nil)
	end, {})
	local toggleMenu = React.useCallback(function()
		setState(function(p: string?)
			return if p ~= commentId then commentId else nil
		end)
	end, { commentId })
	local onActivated = React.useCallback(function()
		setState(nil)
		if onReportComment ~= nil and authorUserId ~= nil then
			onReportComment(commentId, authorUserId)
		end
	end, { onReportComment, commentId, authorUserId })
	local onActivated2 = React.useCallback(function()
		setState(nil)
		if onBlockCommentAuthor ~= nil and authorUserId ~= nil then
			onBlockCommentAuthor(commentId, authorUserId)
		end
	end, { onBlockCommentAuthor, commentId, authorUserId })
	local onActivated3 = React.useCallback(function()
		setState(nil)
		setState2(commentId)
	end, { commentId })
	local onConfirm = React.useCallback(function()
		setState2(nil)
		if onDeleteComment ~= nil and state2 ~= nil then
			onDeleteComment(state2)
		end
	end, { onDeleteComment, state2 })
	local onCancel = React.useCallback(function()
		setState2(nil)
	end, {})

	local items = React.useMemo(
		function()
			local list = {}
			if flag then
				table.insert(list, {
					id = "report",
					text = report,
					onActivated = onActivated,
				})
			end
			if flag2 then
				table.insert(list, {
					id = "block",
					text = block,
					onActivated = onActivated2,
				})
			end
			if v then
				table.insert(list, {
					id = "delete",
					text = delete,
					onActivated = onActivated3,
				})
			end
			return list
		end,
		{
			flag,
			flag2,
			v,
			onActivated,
			onActivated2,
			onActivated3,
			report,
			block,
			delete,
		}
	)

	return {
		items = items,
		isOpen = state == commentId,
		openMenu = openMenu,
		closeMenu = closeMenu,
		toggleMenu = toggleMenu,
		deleteConfirmation = if v and state2 == commentId
			then {
				onConfirm = onConfirm,
				onCancel = onCancel,
			}
			else nil,
	}
end

return useCommentActionsMenu