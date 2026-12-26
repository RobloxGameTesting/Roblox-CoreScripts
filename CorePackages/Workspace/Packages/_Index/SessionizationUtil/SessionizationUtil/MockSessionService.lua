local SessionizationUtil = script:FindFirstAncestor("SessionizationUtil")
local parent = SessionizationUtil.Parent

local Signal = require(parent.AppCommonLib).Signal

local class = {}
class.__index = class

function class.new(sid: string, tag: string)
	local self = {
		sid = sid,
		tag = tag,
		metadata = {},
		children = {},
		timestamp = tick(),
		parent = nil,
	}

	setmetatable(self, { __index = class })

	return self
end

function class:addChild(sid, tag)
	local child = class.new(sid, tag)
	child.parent = self
	self.children[sid] = child
end

function class:dump(p, p2)
	p2 ..= `{p} sid: {self.sid}, tag: {self.tag}\n`
	p ..= "----"
	for _, child in self.children do
		p2 = child:dump(p, p2)
	end

	return p2
end

function findSid(mockRootNode, sid)
	if mockRootNode.sid == sid then
		return mockRootNode
	end

	for _, child in mockRootNode.children do
		local sid2 = findSid(child, sid)
		if sid2 ~= nil then
			return sid2
		end
	end

	return nil
end

local MockSessionService = { MOCK_ROOT_SID = "MOCK_ROOT_SID" }

MockSessionService.__index = MockSessionService

function MockSessionService.new()
	local self = {
		mockRootNode = class.new(MockSessionService.MOCK_ROOT_SID, MockSessionService.MOCK_ROOT_SID),
		SessionChangedSignal = Signal.new(),
	}

	setmetatable(self, { __index = MockSessionService })

	return self
end

function MockSessionService:_resetMockData()
	self.mockRootNode = class.new(MockSessionService.MOCK_ROOT_SID, MockSessionService.MOCK_ROOT_SID)
end

function MockSessionService:_findSid(sid)
	return findSid(self.mockRootNode, sid)
end

function MockSessionService:_dumpSessionTree()
	if self.mockRootNode ~= nil then
		return self.mockRootNode:dump("", "")
	end
	return "Root node is nil!"
end

function MockSessionService.GetRootSID(p)
	return p.MOCK_ROOT_SID
end

function MockSessionService:SetSession(sid, p, value)
	local sid2 = findSid(self.mockRootNode, sid);
	(sid2 or self.mockRootNode):addChild(p, value)
end

function MockSessionService:ReplaceSession(sid, p)
	local sid2 = findSid(self.mockRootNode, sid)
	if sid2 ~= nil and sid2.parent ~= nil then
		sid2.parent.children[sid] = nil
		sid2.parent:addChild(sid, p)
	end
end

function MockSessionService:RemoveSession(sid)
	local sid2 = findSid(self.mockRootNode, sid)
	if sid2 ~= nil then
		local parent = sid2.parent
		if parent ~= nil then
			parent.children[sid] = nil
		end
	end
end

function MockSessionService:GetMetadata(sid, key)
	local sid2 = findSid(self.mockRootNode, sid)
	if sid2 ~= nil then
		return sid2.metadata[key]
	end

	return nil
end

function MockSessionService:SetMetadata(sid, key, value)
	local sid2 = findSid(self.mockRootNode, sid)
	if sid2 ~= nil then
		sid2.metadata[key] = value
	end
end

function MockSessionService:SessionExists(sid): boolean
	local sid2 = findSid(self.mockRootNode, sid)
	return sid2 ~= nil
end

function MockSessionService:RemoveSessionsWithMetadataKey(p)
	if p == nil then
		return
	end

	local function findNodeWithMetadataKey(key, mockRootNode)
		if mockRootNode ~= nil then
			if mockRootNode.metadata[key] ~= nil then
				return mockRootNode
			end

			for _, child in mockRootNode.children do
				local node = findNodeWithMetadataKey(key, child)
				if node ~= nil then
					return node
				end
			end
		end

		return nil
	end

	local node = findNodeWithMetadataKey(p, self.mockRootNode)
	while node ~= nil do
		self:RemoveSession(node.sid)
		node = findNodeWithMetadataKey(p, self.mockRootNode)
	end
end

function MockSessionService:generateSessionInfoString(_, _, _, _): string
	return ""
end

function MockSessionService:GetSessionTag(sid)
	local sid2 = findSid(self.mockRootNode, sid)
	if sid2 ~= nil then
		return sid2.tag
	end
	return ""
end

return MockSessionService