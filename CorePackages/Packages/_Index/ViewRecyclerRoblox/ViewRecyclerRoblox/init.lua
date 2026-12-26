local FFlagViewRecyclerReact084 = require(script.Flags).FFlagViewRecyclerReact084
local FFlagViewRecyclerReact08 = require(script.Flags).FFlagViewRecyclerReact08

local AttachedViewportOverlay = require(script.RobloxAdapter.AttachedViewportOverlay)
local CanvasItemPlacer = require(script.RobloxAdapter.CanvasItemPlacer)
local ViewRecycler = require(script.Parent.ViewRecycler)

local HostPlacement = require(script.RobloxAdapter.HostPlacement)
local HostPresentationPhase = require(script.RobloxAdapter.HostPresentationPhase)

local MeasurementBatcher = require(script.RobloxAdapter.MeasurementBatcher)
local Measurer = require(script.RobloxAdapter.Measurer)
local ReparentableHost = require(script.RobloxAdapter.ReparentableHost)

local ScrollHost = require(script.RobloxAdapter.ScrollHost)
local ScrollbarOverlay = require(script.RobloxAdapter.ScrollbarOverlay)
local SlotGeometry = require(script.RobloxAdapter.SlotGeometry)

local VacantHosts = require(script.RobloxAdapter.VacantHosts)
local ViewportCoordinator = require(script.RobloxAdapter.ViewportCoordinator)
local createRecyclingScope = require(script.RobloxAdapter.createRecyclingScope)
local createVirtualizer = require(script.RobloxAdapter.createVirtualizer)

local internal = table.freeze({
	ScrollbarOverlay = ScrollbarOverlay,
	VacantHosts = if FFlagViewRecyclerReact084 then VacantHosts else nil,

	AttachedViewportOverlay = if FFlagViewRecyclerReact084 then nil
		elseif FFlagViewRecyclerReact08 then nil
		else AttachedViewportOverlay,

	CanvasItemPlacer = if FFlagViewRecyclerReact084 then nil
		elseif FFlagViewRecyclerReact08 then nil
		else CanvasItemPlacer,

	HostPlacement = if FFlagViewRecyclerReact084 then nil elseif FFlagViewRecyclerReact08 then nil else HostPlacement,
	ScrollHost = if FFlagViewRecyclerReact084 then nil elseif FFlagViewRecyclerReact08 then nil else ScrollHost,
})

return table.freeze({
	createRecyclingScope = createRecyclingScope.create,
	createVirtualizer = createVirtualizer,
	ChatPreset = ViewRecycler.ChatPreset,
	HostPresentationPhase = HostPresentationPhase,
	ReparentableHost = ReparentableHost,
	SlotGeometry = SlotGeometry,
	ViewportCoordinator = ViewportCoordinator,
	Internal = internal,
	["jest.config"] = script["jest.config"],

	MeasurementBatcher = if FFlagViewRecyclerReact084 then nil
		elseif FFlagViewRecyclerReact08 then nil
		else MeasurementBatcher,

	Measurer = if FFlagViewRecyclerReact084 then nil elseif FFlagViewRecyclerReact08 then nil else Measurer,
})