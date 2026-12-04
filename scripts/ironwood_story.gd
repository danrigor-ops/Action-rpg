extends RefCounted
## Chapter 2 beats. Longer reveals alternate with playable discovery.

const SCENES := {
	"ironwood_arrival": [
		["BRAKKA", "Mum used to take me down this line. We'd bring two buns. One for the road, one for when the road disagreed."],
		["RAY", "Does it disagree often?"],
		["BRAKKA", "It stole the drive belt. Give that freight cart a shove with the Steam Pommel."],
		["BRAKKA", "And a bramble imp nicked the valve wheel. Says its tree won't pass the steering test without one."],
	],
	"freight_manifest": [
		["RAY", "APPROVED FOR CROWN SERVICE. The crates marked WATER are all being sent uphill."],
		["BRAKKA", "Mum drew an arrow the other way. See the little hook at the end? That's her handwriting."],
	],
	"tram_boarding": [
		["BRAKKA", "Belt and wheel are in. Hold this lever here. My mum taught me to listen for one click, not three."],
		["RAY", "One click. Is there a different lever for brakes?"],
		["BRAKKA", "That is also the brakes. Give me room to work it. If any imps board, keep them clear of the deck."],
	],
	"tram_arrival": [
		["RAY", "Those brakes work quite well."],
		["BRAKKA", "That was the uphill bit."],
		["RAY", "So what was the burning smell?"],
		["BRAKKA", "Downhill bit."],
	],
	"twins_intro": [
		["TROLL ON THE LEFT", "Passenger fare. One ogre and one suspiciously small ogre."],
		["TROLL ON THE RIGHT", "New crown water surcharge. And a second fare for listening to him explain it."],
		["RAY", "We brought our own water."],
		["TROLL ON THE LEFT", "That'll be the baggage surcharge."],
		["BRAKKA", "They still turn at the carriage bell. Ring it while they're winding up, then hit the buckle."],
	],
	"bridgehook_fitted": [
		["RAY", "Did they charge us for the hook?"],
		["BRAKKA", "They charged each other. I left them a receipt."],
		["BRAKKA", "Press B to grab a distant handle or pull light loot closer. Mum kept one of these in her survey kit."],
	],
	"gorge_arrival": [
		["BRAKKA", "There. She used to test her level from this ledge. I'd lean right out until she told me off."],
		["RAY", "I can tell you off now if it'd help."],
		["BRAKKA", "You can hook that brass ring. That's the footbridge release."],
	],
	"signal_echo_knocks": [
		["DAMA, ON TAPE", "Three knocks. Maintenance spur on the north bank. Stand by the chipped post and play that back."],
		["RAY", "She left instructions on a tape that's older than the bridge."],
		["BRAKKA", "She left instructions on my sandwiches. Mostly about not touching the valves."],
	],
	"signal_echo_cache": [
		["DAMA, ON TAPE", "Brakka, one plank's loose, so I put the good spanner in the chest. If you borrow it, bring it back before I notice."],
		["BRAKKA", "I put it back every time."],
		["DAMA, ON TAPE", "Yes, I noticed you putting it back. I sharpened the pencil you left in its place."],
		["BRAKKA", "She never did tell me how she knew. Take the scrap, Ray. Leave the spanner."],
	],
	"reservoir_plans": [
		["RAY", "That's a reservoir, isn't it? They brought railway all the way here for a hole that never got dug."],
		["BRAKKA", "Mum marked the highest spring. Water would've reached the city without touching the crown's engine."],
		["BRAKKA", "Here, next to the sluice. That's where I sat. She drew me as a triangle because I wouldn't keep still."],
		["RAY", "CANCELLED. Funds transferred to the engine. Did they stamp it right over your head?"],
		["SIR GORRIN", "They sent the bill for the stamp twice. You're standing on my survey line."],
	],
	"gorrin_meeting": [
		["SIR GORRIN", "Sir Gorrin Vale. I surveyed this gorge for Dama. King Varruk sent me to bring you in."],
		["BRAKKA", "You can do that after you tell me where my mum is."],
		["SIR GORRIN", "The Drowned Guildhall. Wells were going dry, and His Majesty wanted someone to blame before supper."],
		["BRAKKA", "Is she alive?"],
		["SIR GORRIN", "She sent her breakfast back yesterday. Said the porridge could patch a leak. I'd take that as a good sign."],
		["RAY", "What happens if the king finds us first?"],
		["SIR GORRIN", "He'll find a report about a broken bridge. Take the plans and use the old service crossing."],
	],
}
