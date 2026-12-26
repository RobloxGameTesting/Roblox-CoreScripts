local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerReact").Flags).FFlagViewRecyclerReact084
local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)
local ViewRecyclerRoblox = require(ViewRecyclerReact.Parent.ViewRecyclerRoblox)
local Signals = require(ViewRecyclerReact.Parent.Signals)
local HostPresentationPhase = ViewRecyclerRoblox.HostPresentationPhase
local ReparentableHost = ViewRecyclerRoblox.ReparentableHost

local kind = table.freeze({
	List = "list",
	Composition = "composition",
	Rect = "rect",
})

local resetReparented = if FFlagViewRecyclerReact084
	then function(guiObject)
		guiObject.AnchorPoint = Vector2.zero

		guiObject.ZIndex = 1
	end
	else function(_, state, _)
		ReparentableHost.detach(state)
		state.AnchorPoint = Vector2.zero
		state.Position = UDim2.new()
		state.Size = UDim2.new()
		state.AutomaticSize = Enum.AutomaticSize.None

		state.ZIndex = 1
	end

local function attachNowhere(_, _) end

local function readValue(p, _)
	return p
end

local behaviors = table.freeze(if FFlagViewRecyclerReact084 then {
	[kind.List] = table.freeze({
		sameOwner = function(a, b): boolean
			return a.sink == b.sink
		end,
		attach = attachNowhere,
		present = function(p, host, p2, phase)
			p2.sink.apply(p, {
				host = host,
				phase = phase,
				state = p2.state,
			})
		end,
		detach = function(p, _, p2)
			p2.sink.apply(p, nil)
		end,
		readItem = readValue,
	}),
	[kind.Composition] = table.freeze({
		sameOwner = function(a, b): boolean
			return a.placementId == b.placementId
		end,
		attach = attachNowhere,
		present = function(_, props, data, p)
			if props.Parent ~= data.placeholder or props.AutomaticSize ~= data.automaticSize then
				data.vacantHosts.reclaim(props)
				ReparentableHost.place(props, data)
			end
			props.Visible = p ~= HostPresentationPhase.Hidden
		end,
		detach = function(_, p, p2)
			resetReparented(p)

			p2.vacantHosts.hold({ p })
		end,

		readItem = function(callback, p)
			return callback(p)
		end,
	}),
	[kind.Rect] = table.freeze({
		sameOwner = function(a, b): boolean
			return a.rectPlacement == b.rectPlacement
		end,

		attach = function(state, p)
			p.vacantHosts.reclaim(state)
			if state.Parent ~= p.container then
				state.AutomaticSize = Enum.AutomaticSize.None
				state.Parent = p.container
			end
		end,
		present = function(_, guiObject, _, p)
			guiObject.Visible = p ~= HostPresentationPhase.Hidden
		end,
		detach = function(_, p, p2)
			resetReparented(p)
			p2.vacantHosts.leave(p)
		end,
		readItem = readValue,
	}),
} else {
	[kind.List] = table.freeze({
		sameOwner = function(a, b): boolean
			return a.sink == b.sink
		end,
		attach = attachNowhere,
		present = function(p, host, p2, phase)
			p2.sink.apply(p, {
				host = host,
				phase = phase,
				state = p2.state,
			})
		end,
		detach = function(p, _, p2)
			p2.sink.apply(p, nil)
		end,
		readItem = readValue,
	}),
	[kind.Composition] = table.freeze({
		sameOwner = function(a, b): boolean
			return a.placementId == b.placementId
		end,
		attach = attachNowhere,
		present = function(_, props, p, p2)
			if props.Parent ~= p.placeholder or props.AutomaticSize ~= p.automaticSize then
				ReparentableHost.place(props, p)
			end
			props.Visible = p2 ~= HostPresentationPhase.Hidden
		end,
		detach = resetReparented,
		readItem = function(callback, p)
			return callback(p)
		end,
	}),
	[kind.Rect] = table.freeze({
		sameOwner = function(a, b): boolean
			return a.rectPlacement == b.rectPlacement
		end,

		attach = function(state, p)
			if state.Parent ~= p.container then
				state.AutomaticSize = Enum.AutomaticSize.None
				state.Parent = p.container
			end
		end,
		present = function(_, guiObject, _, p)
			guiObject.Visible = p ~= HostPresentationPhase.Hidden
		end,
		detach = resetReparented,
		readItem = readValue,
	}),
})

return table.freeze({
	Kind = kind,
	behaviors = behaviors,
})