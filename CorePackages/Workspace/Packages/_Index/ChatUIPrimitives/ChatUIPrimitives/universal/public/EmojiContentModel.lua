local EmojiContentModel = require(script.Parent.Parent.ContentKinds.Emoji.EmojiContentModel)

local EmojiContentModel2 = {}

function EmojiContentModel2.fromEmoji(p: string, p2: string?, p3: string?)
	return EmojiContentModel.fromEmoji(p, p2, p3)
end

return EmojiContentModel2