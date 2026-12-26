local CommonMark = script:FindFirstAncestor("CommonMark")
local BlockQuote = require(CommonMark.node.BlockQuote)
local BulletList = require(CommonMark.node.BulletList)
local Code = require(CommonMark.node.Code)
local CustomBlock = require(CommonMark.node.CustomBlock)
local CustomNode = require(CommonMark.node.CustomNode)
local Delimited = require(CommonMark.node.Delimited)
local Document = require(CommonMark.node.Document)
local Emphasis = require(CommonMark.node.Emphasis)
local FencedCodeBlock = require(CommonMark.node.FencedCodeBlock)
local HardLineBreak = require(CommonMark.node.HardLineBreak)
local Heading = require(CommonMark.node.Heading)
local HtmlBlock = require(CommonMark.node.HtmlBlock)
local HtmlInline = require(CommonMark.node.HtmlInline)
local Image = require(CommonMark.node.Image)
local IndentedCodeBlock = require(CommonMark.node.IndentedCodeBlock)
local Link = require(CommonMark.node.Link)
local LinkReferenceDefinition = require(CommonMark.node.LinkReferenceDefinition)
local ListBlock = require(CommonMark.node.ListBlock)
local ListItem = require(CommonMark.node.ListItem)
local Node = require(CommonMark.node.Node)
local OrderedList = require(CommonMark.node.OrderedList)
local Paragraph = require(CommonMark.node.Paragraph)
local SoftLineBreak = require(CommonMark.node.SoftLineBreak)
local StrongEmphasis = require(CommonMark.node.StrongEmphasis)
local Text = require(CommonMark.node.Text)
local ThematicBreak = require(CommonMark.node.ThematicBreak)

local Nodes = {}

Nodes.BlockQuote = BlockQuote
Nodes.BulletList = BulletList
Nodes.Code = Code
Nodes.Document = Document
Nodes.Emphasis = Emphasis
Nodes.FencedCodeBlock = FencedCodeBlock
Nodes.HardLineBreak = HardLineBreak
Nodes.Heading = Heading
Nodes.HtmlBlock = HtmlBlock
Nodes.HtmlInline = HtmlInline
Nodes.Image = Image
Nodes.IndentedCodeBlock = IndentedCodeBlock
Nodes.Link = Link
Nodes.LinkReferenceDefinition = LinkReferenceDefinition
Nodes.ListItem = ListItem
Nodes.OrderedList = OrderedList
Nodes.Paragraph = Paragraph
Nodes.SoftLineBreak = SoftLineBreak
Nodes.StrongEmphasis = StrongEmphasis
Nodes.Text = Text
Nodes.ThematicBreak = ThematicBreak

function Nodes.between(object, p)
	local nextNode = object:getNext()
	return function()
		if nextNode ~= nil and nextNode ~= p then
			local previousNext = nextNode
			nextNode = previousNext:getNext()
			return previousNext
		end

		return nil
	end
end

return Nodes