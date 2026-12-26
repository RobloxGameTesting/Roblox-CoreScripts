local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent
local ErrorKind = require(GenericChallenges.Types.ErrorKind)
local LuauPolyfill = require(parent.LuauPolyfill)

local ChallengeError = {}
ChallengeError.__index = ChallengeError

function ChallengeError.new(kind, data)
	local self = {}
	self.kind = kind
	self.data = data
	return setmetatable(self, ChallengeError)
end

function ChallengeError.match(value)
	return LuauPolyfill.instanceof(value, ChallengeError)
end

function ChallengeError:matchAbandoned()
	return ChallengeError.match(self) and self.kind == ErrorKind.Abandoned
end

return ChallengeError