local PlainTextContentModel = require(script.Parent.Parent.ContentKinds.PlainText.PlainTextContentModel)

local PlainTextContentModel2 = {}

function PlainTextContentModel2.fromText(p: string)
	return PlainTextContentModel.fromText(p)
end

return PlainTextContentModel2