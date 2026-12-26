local PromptQueueUiTypes = require(script.Parent.PromptQueueUiTypes)

local function getPromptQueueViewKey(data): string
	if data == nil then
		return ""
	end
	local list = {}
	for _, item in data.items do
		table.insert(
			list,
			`{item.id}:{item.attachmentCount or 0}:{item.isPinned == true}:{item.isPending == true}:{item.text}`
		)
	end

	if data.paused ~= nil then
		table.insert(list, `paused={data.paused.reason or "yes"}`)
	end
	if data.isDispatching == true then
		table.insert(list, "dispatching")
	end
	if data.notice ~= nil then
		table.insert(list, `notice={data.notice}`)
	end
	if data.busy ~= nil then
		table.insert(list, `busy={data.busy.kind}:{data.busy.itemId or ""}`)
	end
	return table.concat(list, "\n")
end

return getPromptQueueViewKey