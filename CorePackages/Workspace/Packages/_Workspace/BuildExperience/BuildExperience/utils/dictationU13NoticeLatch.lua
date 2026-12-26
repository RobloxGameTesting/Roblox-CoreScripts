local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local flag = false
local currentUserId

local DictationU13NoticeLatch = {}

function DictationU13NoticeLatch.hasShown()
	return flag and currentUserId == LocalUserIdStore.getCurrentUserId(false)
end
function DictationU13NoticeLatch.markShown()
	flag = true
	currentUserId = LocalUserIdStore.getCurrentUserId(false)
end

function DictationU13NoticeLatch.reset()
	flag = false
	currentUserId = nil
end

return DictationU13NoticeLatch