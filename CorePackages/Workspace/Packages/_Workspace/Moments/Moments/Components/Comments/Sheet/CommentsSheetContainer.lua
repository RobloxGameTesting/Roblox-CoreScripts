local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local CommentsSheetView = require(script.Parent.CommentsSheetView)
local useCommentsSheetViewModel = require(script.Parent.useCommentsSheetViewModel)
local useHideTabBarWhileOpen = require(Moments.ExperienceDetailsSheet.Sheet.useHideTabBarWhileOpen)
local FFlagMomentsTabsBehindModalScrim = require(Moments.Flags.FFlagMomentsTabsBehindModalScrim)

local function TabBarVisibilityController()
	useHideTabBarWhileOpen(true)
	return nil
end

local function CommentsSheetContainer()
	local commentsSheetViewModel = useCommentsSheetViewModel()
	return React.createElement(React.Fragment, nil, {
		Sheet = React.createElement(CommentsSheetView, commentsSheetViewModel),
		TabBarVisibilityController = if not FFlagMomentsTabsBehindModalScrim and commentsSheetViewModel.isOpen
			then React.createElement(TabBarVisibilityController)
			else nil,
	})
end

return React.memo(CommentsSheetContainer)