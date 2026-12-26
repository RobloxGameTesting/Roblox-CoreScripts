local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact08
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecyclerRoblox = require(ViewRecyclerReact.Parent.ViewRecyclerRoblox)

local React = require(ViewRecyclerReact.Parent.React)
local RecyclableViewContext = require(ViewRecyclerReact.ReactAdapter.Private.RecyclableViewContext)
local RecyclableViewReadiness = require(ViewRecyclerReact.ReactAdapter.RecyclableViewReadiness)
local RecyclableViewRegistry = require(ViewRecyclerReact.ReactAdapter.Private.RecyclableViewRegistry)
local ReparentableHost = ViewRecyclerRoblox.ReparentableHost
local RecyclableView = require(ViewRecyclerReact.ReactAdapter.Private.RecyclableView)
local SignalsReact = require(ViewRecyclerReact.Parent.SignalsReact)

local createElement = React.createElement

local function CommitObserver(p)
	local itemView = p.itemView
	local signalState = SignalsReact.useSignalState(itemView.contentRevision)
	React.useLayoutEffect(function()
		itemView.commitContent(signalState)
	end, { signalState, itemView.commitContent })
	return nil
end

local function RecyclableViewHost(props)
	local itemView = props.itemView
	local signal = itemView.signal
	local portalFrame = itemView.portalFrame(false)
	assert(portalFrame ~= nil, "RecyclableViewHost: view host was destroyed before unmount")
	local value = React.useState(function()
		return {
			placement = itemView.compositionPlacement,
			assignmentSignal = signal,
			indexSignal = itemView.indexSignal,
			itemSignal = itemView.itemSignal,
			itemKeySignal = itemView.itemKeySignal,
		}
	end)

	React.useLayoutEffect(function()
		local detachFromPlaceholder
		if not FFlagViewRecyclerReact084 then
			detachFromPlaceholder = nil
			if not FFlagViewRecyclerReact08 then
				function detachFromPlaceholder(parent)
					if portalFrame.Parent == parent then
						ReparentableHost.detach(portalFrame)
					end
				end
			end
		end
		local fn = itemView.bindHost({
			clearSelection = function()
				ReparentableHost.clearSelection(portalFrame)
			end,

			detachFromPlaceholder = if FFlagViewRecyclerReact084 then nil
				elseif FFlagViewRecyclerReact08 then nil
				else detachFromPlaceholder,
		})

		return function()
			ReparentableHost.detach(portalFrame)
			fn()
		end
	end, { itemView, portalFrame })

	local metadata = RecyclableViewRegistry.getMetadata(itemView.itemViewType)
	assert(metadata ~= nil, "RecyclableViewHost: unknown Recyclable view type")
	local content = React.useMemo(function()
		return createElement(metadata.signalComponent, {
			itemSignal = itemView.itemSignal,
			pending = itemView.pending,
		})
	end, { itemView, metadata })

	local signalState = SignalsReact.useSignalState(itemView.hasItem)
	React.useLayoutEffect(function()
		if not signalState then
			return nil
		end
		itemView.setContentMounted(true)
		return function()
			itemView.setContentMounted(false)
		end
	end, { signalState, itemView })
	local children = {}
	if signalState then
		children.Content = content
	end
	if signalState and metadata.readiness == RecyclableViewReadiness.ReadyOnCommit then
		children.Observer = createElement(CommitObserver, { itemView = itemView })
	end

	local element = createElement(RecyclableViewContext.Provider, { value = value }, children)
	return props.createPortal(element, portalFrame)
end

return (React.memo(RecyclableViewHost))