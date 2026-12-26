local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecycler").Flags).FFlagViewRecyclerReact084
local eventKind = table.freeze({
	RangeChanged = "rangeChanged",
	PoolChanged = "poolChanged",
	ItemViewsSynchronized = "itemViewsSynchronized",
	MeasurementsProcessingStarted = "measurementsProcessingStarted",
	MeasurementsProcessed = "measurementsProcessed",
	ScrollCorrection = "scrollCorrection",
})

local rangeKind = table.freeze({
	Visible = "visible",
	Rendered = "rendered",
})

local poolAction = table.freeze({
	Create = "create",
	Acquire = "acquire",
	Release = "release",
	Evict = "evict",
})

local scrollCorrectionSource = table.freeze({
	Data = "data",
	Measurement = "measurement",
	ProgrammaticScroll = "programmaticScroll",
	Policy = FFlagViewRecyclerReact084 and "policy" or nil,
})

return table.freeze({
	EventKind = eventKind,
	PoolAction = poolAction,
	RangeKind = rangeKind,
	ScrollCorrectionSource = scrollCorrectionSource,
})