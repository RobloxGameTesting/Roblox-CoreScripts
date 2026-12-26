local direction = table.freeze({
	Incoming = "Incoming",
	Outgoing = "Outgoing",
})

local position = table.freeze({
	Only = "Only",
	First = "First",
	Middle = "Middle",
	Last = "Last",
})

return table.freeze({
	Direction = direction,
	Position = position,
})