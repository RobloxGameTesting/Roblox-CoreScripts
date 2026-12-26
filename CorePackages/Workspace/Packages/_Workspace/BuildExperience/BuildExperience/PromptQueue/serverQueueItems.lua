local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local PromptQueueTypes = require(script.Parent.PromptQueueTypes)

local ServerQueueItems = {}

function ServerQueueItems.toQueueItem(data, createdAtMs: number?)
	local images
	if data.images ~= nil and #data.images > 0 then
		images = {}
		for _, image in data.images do
			table.insert(images, { uri = image.uri })
		end
	end
	local clone
	if data.resources ~= nil and #data.resources > 0 then
		clone = table.clone(data.resources)
	end
	return {
		id = data.id,
		text = data.text or "",
		images = images,
		resourceAttachments = clone,
		createdAtMs = createdAtMs or 0,
	}
end

function ServerQueueItems.toQueueItems(items)
	local queueItems = {}
	for _, item in items do
		table.insert(queueItems, ServerQueueItems.toQueueItem(item, item.addedAt))
	end
	return queueItems
end

function ServerQueueItems.toNewItem(text: string, images, resourceAttachments, id: string?)
	local list = {}
	for _, image in images do
		table.insert(list, { uri = image.uri })
	end
	return {
		id = id,
		text = text,
		resources = if #resourceAttachments > 0 then table.clone(resourceAttachments) else nil,
		images = if #list > 0 then list else nil,
		clientCopy = { images = images, resourceAttachments = resourceAttachments },
	}
end

function ServerQueueItems.countAttachments(p)
	return (if p.images ~= nil then #p.images else 0) + (if p.resources ~= nil then #p.resources else 0)
end

return ServerQueueItems