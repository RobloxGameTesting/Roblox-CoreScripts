local parent = script.Parent

local parent2 = parent.Parent
local StoryMiddleware = require(parent2.MarkdownCore).StoryMiddleware
local Roact = require(parent2.Dev.Roact)

return {
	name = "InlineLayout",
	exclude = { "_Index" },
	storyRoots = { parent },
	mapStory = StoryMiddleware,
	roact = Roact,
}