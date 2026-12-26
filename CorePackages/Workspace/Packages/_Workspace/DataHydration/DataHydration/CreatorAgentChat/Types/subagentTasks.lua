local subagentTaskStatus = table.freeze({
	Pending = "Pending",
	InProgress = "InProgress",
	Done = "Done",
	Error = "Error",
	Deleted = "Deleted",
})

local subagentTaskCategory = table.freeze({
	Gameplay = "Gameplay",
	Art = "Art",
	Audio = "Audio",
	Marketing = "Marketing",
})

return {
	SubagentTaskStatus = subagentTaskStatus,
	SubagentTaskCategory = subagentTaskCategory,
}