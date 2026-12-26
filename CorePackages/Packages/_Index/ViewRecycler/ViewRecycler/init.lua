local FFlagViewRecyclerReact084 = require(script.Flags).FFlagViewRecyclerReact084
local AutoScrollPolicy = require(script.Core.Enums.AutoScrollPolicy)
local Axis = require(script.Core.Enums.Axis)
local ChatPreset = require(script.Core.ViewportBehavior.ChatPreset)
local DataPrefetch = require(script.Core.DataPrefetch)
local DataSource = require(script.Core.DataSource)
local DataSourceChangeType = require(script.Core.Enums.DataSourceChangeType)
local Diagnostics = require(script.Core.Diagnostics)
local IdentityKind = require(script.Core.Enums.IdentityKind)
local Layout = require(script.Core.Layout)
local PinnedItems = require(script.Core.PinnedItems)
local PinnedPosition = require(script.Core.Enums.PinnedPosition)
local ReachedThreshold = require(script.Core.ViewportBehavior.ReachedThreshold)
local Recycling = require(script.Core.Recycling)
local ScrollAlignment = require(script.Core.Enums.ScrollAlignment)

local ScrollMotion = require(script.Core.Virtualizer.ScrollMotion)
local ScrollObservationKind = require(script.Core.Enums.ScrollObservationKind)
local ShallowTable = require(script.Internal.ShallowTable)
local Types = require(script.Core.Types)
local createScope = Recycling.createScope
local SlotBinder = require(script.Core.Recycling.SlotBinder)
local Virtualizer = require(script.Core.Virtualizer.Virtualizer)

local adapter = table.freeze({
	createRecyclingScope = createScope,
	createVirtualizer = Virtualizer,
	createSlotBinder = SlotBinder,
	_Private = table.freeze({
		ReachedThreshold = if FFlagViewRecyclerReact084 then ReachedThreshold else nil,
		ShallowTable = ShallowTable,
		ScrollMotion = if FFlagViewRecyclerReact084 then ScrollMotion else nil,
	}),
})

return table.freeze({
	DataSource = DataSource,
	Diagnostics = Diagnostics,
	Layout = Layout,
	ChatPreset = ChatPreset,
	Axis = Axis,
	AutoScrollPolicy = AutoScrollPolicy,
	ScrollAlignment = ScrollAlignment,
	ScrollObservationKind = ScrollObservationKind,
	PinnedPosition = PinnedPosition,
	IdentityKind = IdentityKind,
	DataPrefetchEdge = DataPrefetch.Edge,
	DataSourceChangeType = DataSourceChangeType,
	Adapter = adapter,
	["jest.config"] = script["jest.config"],
})