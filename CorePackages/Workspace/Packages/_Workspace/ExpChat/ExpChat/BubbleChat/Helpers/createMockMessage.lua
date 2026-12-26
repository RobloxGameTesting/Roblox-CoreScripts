local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Dictionary = require(parent.llama).Dictionary

local count = 0

local function createMockMessage(p)
	count += 1

	return Dictionary.join({
		name = "Foo",
		id = tostring(count),
		userId = "1",
		text = "Hello, World!",
		timestamp = count,
	}, p)
end

return createMockMessage