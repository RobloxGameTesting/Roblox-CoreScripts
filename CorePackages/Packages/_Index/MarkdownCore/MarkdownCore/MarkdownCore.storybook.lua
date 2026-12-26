local parent = script.Parent
local StoryMiddleware = require(parent.StoryMiddleware)
local Roact = require(parent.Parent.Dev.Roact)

return {
	name = "MarkdownCore",
	exclude = { "_Index" },
	storyRoots = { parent },
	mapStory = StoryMiddleware,
	roact = Roact,
}