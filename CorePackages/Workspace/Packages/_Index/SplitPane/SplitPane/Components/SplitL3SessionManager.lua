local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local RoactServices = require(parent.RoactServices).RoactServices
local AppSessionService = require(parent.RoactServiceTags).AppSessionService
local SignalsReact = require(parent.SignalsReact)
local SplitL3SessionHelper = require(script.Parent.Parent.Utils.SplitL3SessionHelper)
local SplitL3Store = require(script.Parent.Parent.Stores.SplitL3Store)
local SplitPaneStore = require(script.Parent.Parent.Stores.SplitPaneStore)
local SplitPaneContext = require(script.Parent.Parent.Context.SplitPaneContext)

local function SplitL3SessionManagerActive(p)
	local store = SplitL3Store.getStore()
	local signalState = SignalsReact.useSignalState(store.getSplitL2SessionVersion)
	local signalState2 = SignalsReact.useSignalState(store.getPendingSplitSubPaneTag)
	local signalState3 = SignalsReact.useSignalState(store.getPendingSplitSubPaneDetail)
	local sessionService = p.sessionService

	React.useLayoutEffect(function()
		if sessionService == nil then
			return
		end
		SplitL3SessionHelper.applySplitSubPaneSession(sessionService, signalState2, signalState3)
	end, { signalState, signalState2, signalState3, sessionService })

	React.useEffect(function()
		if sessionService == nil or sessionService.SessionChangedSignal == nil then
			return
		end
		local sessionChangedSignalConnection = sessionService.SessionChangedSignal:connect(function()
			local store = SplitL3Store.getStore()
			SplitL3SessionHelper.applySplitSubPaneSession(
				sessionService,
				store.getPendingSplitSubPaneTag(false),
				store.getPendingSplitSubPaneDetail(false)
			)
		end)
		return function()
			sessionChangedSignalConnection:disconnect()
			SplitL3SessionHelper.applySplitSubPaneSession(sessionService, nil)
		end
	end, { sessionService })

	return nil
end

local function SplitL3SessionManager(props)
	local sessionService = props.sessionService
	local signalState = SignalsReact.useSignalState(SplitPaneStore.getStore().getIsBreakpointEnabled)
	local splitPane = React.useContext(SplitPaneContext)
	local resolveEligibility = splitPane.resolveEligibility

	React.useLayoutEffect(function()
		if signalState then
			return
		end
		if sessionService == nil then
			return
		end
		SplitL3SessionHelper.applySplitSubPaneSession(sessionService, nil)
	end, { signalState, sessionService })

	React.useLayoutEffect(function()
		if props.connectRouteSignal == nil then
			return
		end
		return SplitL3SessionHelper.subscribeToRouteSignal(props.connectRouteSignal, resolveEligibility)
	end, { props.connectRouteSignal, resolveEligibility })

	if not signalState then
		return nil
	end

	return React.createElement(SplitL3SessionManagerActive, { sessionService = sessionService })
end

return RoactServices.connect({ sessionService = AppSessionService })(SplitL3SessionManager)