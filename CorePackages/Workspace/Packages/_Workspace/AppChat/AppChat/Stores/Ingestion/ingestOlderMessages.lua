local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)

local buildValidMessages = require(script.Parent.buildValidMessages)
local ingestBatch = require(script.Parent.ingestBatch)
local IngestOperation = require(script.Parent.IngestOperation)

local function ingestOlderMessages(p: string, p2, p3: string?)
	local validMessages = buildValidMessages(p, p2)
	return ingestBatch(p, validMessages, IngestOperation.AppendAndAdvanceCursor, p3)
end

return ingestOlderMessages