local BuildExperience = script:FindFirstAncestor("BuildExperience")

local getComposerMaxUtf16Length = require(script.Parent.getComposerMaxUtf16Length)
local limitUtf16Length = require(BuildExperience.utils.limitUtf16Length)

local function limitComposerText(p: string)
	return limitUtf16Length(p, getComposerMaxUtf16Length())
end

return limitComposerText