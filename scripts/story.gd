extends RefCounted

# Each beat is addressed by its gameplay trigger. Keep turns in speaking order.
const SCENES := {
	"closing_time": [
		["UNCLE", "Last repair, Ray. The customer says this one eats every tape she puts in."],
		["RAY", "You said you'd close an hour ago."],
		["UNCLE", "I was waiting to hear if you'd fixed it. Try our test deck."],
	],
	"shop_repair": [
		["RAY", "Pinch roller was stuck. It's turning now. Let's hear it."],
		["UNCLE, ON TAPE", "Ray, sweep under the counter."],
		["RAY", "You recorded that on purpose."],
		["UNCLE", "And it's the clearest it's ever sounded. Set the clock for me before I go, can?"],
	],
	"shop_clock": [
		["RAY", "Your red seven's peeling again."],
		["UNCLE", "Don't scrape it off. You painted that for me."],
		["RAY", "I held the ladder. You painted it."],
		["UNCLE", "Then we're both responsible. Oh, there's an unlabelled tape by the till. Give it a listen, then lock up."],
	],
	"first_recording": [
		["VOICE ON TAPE", "Mum? The pressure's climbing again. Are you there?"],
		["RAY", "Hello? This isn't our test tape."],
		["VOICE ON TAPE", "If you can hear me, pull the red lever. The lift's about to drop!"],
		["BRAKKA", "Tyre iron, by your feet. Jam the gears!"],
	],
	"workshop_arrival": [
		["RAY", "Is there a way back up? My uncle's expecting me to lock the shop."],
		["BRAKKA", "That lift goes to the furnace, not a shop. Who are you?"],
		["RAY", "Ray. Melaka. I put a cassette in and heard you asking for your mum."],
		["BRAKKA", "You heard that? Come here. Something's wrong with my recorder."],
	],
	"brakka_recorder": [
		["BRAKKA", "The service line went dead. I've been calling her since yesterday."],
		["RAY", "That reel's turning but the tape isn't moving. Let me look."],
	],
	"service_recording": [
		["RAY", "The roller's stuck. Uncle would tell me to stop pulling and turn it by hand."],
		["DAMA, ON TAPE", "Brakka, write down the pressure before you touch the valve. I'll check your figures when I'm back."],
		["BRAKKA", "...I wrote them down."],
		["RAY", "When did she leave that?"],
		["BRAKKA", "Before she stopped answering. Keep your tape with you, Ray. If it heard my call, it might hear hers."],
	],
	"meet_mimic": [
		["BRAKKA", "I put a blade on your tyre iron. You'll need it if we're going near the furnace."],
		["RAY", "The kettle has teeth."],
		["BRAKKA", "It wasn't like that when Mum bought it. Mind the lid when it flashes."],
	],
	"enter_furnace": [
		["BRAKKA", "Borrow a pressure tool. Bring me two pieces of scrap and whatever the foreman coughs up."],
		["RAY", "Do I ask him nicely?"],
		["BRAKKA", "You could. The last person to ask nicely lost a lunchbox."],
	],
	"basilisk_intro": [
		["BOILER BASILISK", "HSSS! NO UNAUTHORISED LUNCH BREAKS!"],
		["RAY", "Tell me that's the kettle's big brother."],
		["BRAKKA", "That's the foreman. See the scorch marks? It charges straight down the old firing lane."],
	],
	"basilisk_return": [
		["BRAKKA", "A pressure bladder. Put it on the bench before it sneezes."],
		["RAY", "There's a bit of my uncle's clock stuck to it. He painted that number seven himself."],
	],
	"steam_fitted": [
		["BRAKKA", "Here's your Steam Pommel. The crown's freight mark is stamped on that clock too."],
		["RAY", "Mark? It was hanging in our shop ten minutes ago."],
		["BRAKKA", "The engine's pulling more than water. Take the side passage. We need to find where the freight went."],
	],
	"mimic_retry": [
		["BRAKKA", "Watch the lid. It flashes before the kettle jumps. That flash is your chance to guard."],
	],
	"basilisk_retry": [
		["RAY", "Valve open. Stand on the stripe, then dodge sideways before he reaches me."],
	],
	"cinder_clock_reveal": [
		["RAY", "That red seven."],
		["BRAKKA", "What is it?"],
		["RAY", "Uncle's clock. I set it before he left."],
		["BRAKKA", "It's wedged under a crown freight tag. This boiler's getting things sent down from the engine."],
		["RAY", "What else did it take?"],
	],
	"cinder_departure": [
		["BRAKKA", "Mum took the engine logs to the palace when the ward stopped getting water. She said she'd be home that night."],
		["RAY", "Then we follow the freight. If she kept the logs, she might know what happened to my shop."],
		["BRAKKA", "And if the crown doesn't want us asking?"],
		["RAY", "We start by finding your mum."],
		["BRAKKA", "All right. Ironwood first. I'll show you the tram."],
	],
	"ironwood_arrival": [
		["BRAKKA", "The drive belt's under the freight cart. Give it a shove with the Steam Pommel."],
		["BRAKKA", "A bramble imp nicked the valve wheel. Said it needed steering for its tree."],
	],
	"tram_boarding": [
		["BRAKKA", "Belt and valve wheel are in. That should get us down the hill."],
		["RAY", "What about the brakes?"],
		["BRAKKA", "We'll try those at the bottom. Keep any imps that jump aboard off the deck."],
	],
	"twins_intro": [
		["TROLL ON THE LEFT", "Passenger fare. One ogre and one suspiciously small ogre."],
		["TROLL ON THE RIGHT", "Plus the new crown water surcharge. And a second fare for listening to him explain it."],
		["RAY", "We brought our own water."],
		["TROLL ON THE LEFT", "That'll be the baggage surcharge."],
		["BRAKKA", "Ring the carriage bell while they're winding up. Both heads will turn. Hit the buckle."],
	],
	"bridgehook_fitted": [
		["BRAKKA", "Bridgehook fitted. Press B to grab a distant handle or drag light loot over."],
		["RAY", "Did they charge us for the hook?"],
		["BRAKKA", "They charged each other. I left them a receipt."],
	],
	"gorge_arrival": [
		["BRAKKA", "Aim across the gorge and hook the brass ring. That's the footbridge release."],
	],
	"reservoir_plans": [
		["RAY", "A reservoir. Is this why the railway goes out here?"],
		["BRAKKA", "That's Mum's handwriting. She planned to catch spring runoff here and pipe it to the city."],
		["RAY", "There's a crown seal across the bottom. Cancelled. Funds diverted to the engine."],
		["SIR GORRIN", "You're standing on my survey line."],
	],
	"gorrin_meeting": [
		["SIR GORRIN", "Sir Gorrin Vale. I marked this line twenty years ago. King Varruk sent me to bring you to the palace."],
		["BRAKKA", "Then you know Dama Flintjaw. Where is she?"],
		["SIR GORRIN", "They put her in the Drowned Guildhall. The wells were running dry, and His Majesty wanted one answer by morning."],
		["RAY", "What happens if the king finds us first?"],
		["SIR GORRIN", "I'll report that I found a broken bridge. Take the plans and use the old service crossing."],
	],
	"tram_arrival": [
		["RAY", "Those brakes work quite well."],
		["BRAKKA", "That was the uphill bit."],
	],
	"siding_retry": [
		["BRAKKA", "Get up, Ray. Watch the imp flash before it charges."],
	],
	"tram_retry": [
		["BRAKKA", "We're still on the rails. Give yourself room to dodge before you swing."],
	],
	"twins_retry": [
		["BRAKKA", "Stay near the bell. Ring when they wind up, then go for the buckle."],
	],
	"capital_arrival": [
		["RAY", "That queue goes all the way around the square. Is there any water in the well?"],
		["BRAKKA", "There'll be a little when the palace tank fills. Mum wrote the ration chart. She used to queue with everyone else."],
		["RAY", "We'll get her out. How do we cross?"],
		["BRAKKA", "Hook that ring. The old waterworks has a service route into the guildhall."],
	],
	"waterworks_arrival": [
		["BRAKKA", "A supply cart's pinning the flow valve. Steam it clear, then hook the sluice ring."],
	],
	"voice_in_cell": [
		["VOICE IN THE CELL", "If that's Brakka's steam fitting, you've scratched the paint on another valve."],
		["BRAKKA", "That's her. Mum, I'm getting you out."],
	],
	"dama_freed": [
		["BRAKKA", "You could've told me where you were going."],
		["DAMA", "I thought the king would listen once he saw the intake figures. I should've told you first."],
		["RAY", "The engine found something from my shop. Is Melaka here somewhere?"],
		["DAMA", "Under us, in a manner of speaking. Same river bend, many lifetimes later. You're standing where Melaka used to be."],
		["DAMA", "I approved a trickle from the old river during the drought. The first surge pushed water back through the intake. It flooded the streets on your side."],
		["BRAKKA", "I tried to call you on the service line. The engine caught that call and pulled Ray through."],
		["DAMA", "The cassette kept a recording of the moment you left, Ray. Varruk can use it to hold the intake open at your town."],
	],
	"kraken_intro": [
		["WELL KRAKEN", "My subjects may approach. The bucket stays on. It is a crown."],
		["RAY", "How many subjects do you have?"],
		["WELL KRAKEN", "Three wells' worth of me."],
		["DAMA", "Watch for the ripples. Guard the slap or dodge away. Hit the arm once it lands."],
	],
	"cistern_arrival": [
		["DAMA", "Bring the ink pearl to the bench. This used to be my test cistern. I marked the viewing control, but the crown painted over it."],
	],
	"ink_fitted": [
		["DAMA", "Ink Guard fitted. A timed block releases ink. Try it next to the survey mark on the floor."],
		["RAY", "The ink goes on the floor and not my shoes?"],
		["BRAKKA", "You have very optimistic shoes."],
	],
	"first_window": [
		["RAY", "That's Uncle's workbench. The water's already under it. Can he hear us?"],
		["DAMA", "The test window only lets us watch. We can shut the engine down, but the town still needs water."],
		["BRAKKA", "We brought your reservoir plan. What are we missing?"],
		["DAMA", "A pressure regulator. The crown sold the spare to the Gilded Ledger Vault."],
		["BRAKKA", "I know the dragon who runs it. He's going to want receipts."],
	],
	"wisp_retry": [
		["DAMA", "Wait for the wisp to flash, then guard. Let the ink take the hit."],
	],
	"kraken_retry": [
		["DAMA", "Stay outside the ripple until the arm lands. Then move in and swing."],
	],
	"vault_arrival": [
		["BRAKKA", "Lot Seven. That's our regulator. This dragon can repossess a bridge while you're standing on it."],
		["RAY", "Can he do that legally?"],
		["BRAKKA", "He wrote the law. Try your Ink Guard on the ledger. Mum says there's an erased entry under the sale."],
	],
	"read_emergency_clause": [
		["RAY", "There it is. Lot Seven. Reserved for public use in a water emergency."],
		["BRAKKA", "They crossed it out the day Varruk bought his engine. Bring the ledger. He can argue with his own handwriting."],
	],
	"vault_catwalk_arrival": [
		["BRAKKA", "Hook the service ring. We can reach the auction floor under the balcony."],
	],
	"wyrm_intro": [
		["AUDITOR WYRM", "Lot Seven. Do I hear a hundred crowns?"],
		["RAY", "Section Seven. Public use in a water emergency. There are people queueing at empty wells."],
		["AUDITOR WYRM", "I take written objections. Your floor is hereby repossessed."],
		["BRAKKA", "Clear the marked lots, or file a claim at the little desk while he posts notice. Let's see him stamp his own paperwork."],
	],
	"regulator_released": [
		["AUDITOR WYRM", "Fine. The regulator is released under Section Seven. I keep the receipt."],
		["RAY", "Can you stamp it? In case the next person asks us to fight the floor."],
		["BRAKKA", "Take the counterweight to the bench. We're going out through the drain."],
	],
	"counterweight_fitted": [
		["BRAKKA", "Counterweight Core fitted. Hold G to stand firm in the flow. Press E beside a latch."],
		["RAY", "A sword with a parking brake. Finally."],
	],
	"drain_arrival": [
		["BRAKKA", "Walk along the dry bank. Step in beside each latch and anchor before the water pushes you away."],
	],
	"regulator_handover": [
		["DAMA", "That's the one. It will feed the first district if we can reopen the sluice at Flint Keep."],
		["SIR GORRIN", "Varruk sent knights to close it. They have my old orders."],
		["RAY", "Can you get them to listen?"],
		["SIR GORRIN", "I'll give them a new order in person. I'll meet you at the intake."],
	],
	"wyrm_retry": [
		["BRAKKA", "The middle aisle stays put. Use it when he marks the rest of the floor."],
	],
	"flint_arrival": [
		["DAMA", "Fit the regulator, then anchor beside the sluice and open it. I'll watch the pressure."],
		["SIR GORRIN", "I'll get the other knights out of your way. The courtyard captain won't leave his post until he's had breakfast."],
		["RAY", "That sounds oddly specific."],
		["SIR GORRIN", "I served under him. It was a difficult posting."],
	],
	"crumbs_intro": [
		["SIR CRUMBS", "I have orders to hold this courtyard until relieved. Breakfast would be a relief."],
		["RAY", "We're trying to get water to your city."],
		["SIR CRUMBS", "Then I hope you've allowed for tea."],
		["BRAKKA", "Use the toast launcher when he winds up for a dive. He'll land to catch it."],
	],
	"feather_fitted": [
		["BRAKKA", "He left his pinion feather and a request for jam. I used the feather for this spring."],
		["BRAKKA", "Face that switch, dodge with X, then swing with Z before the step is over. It'll reach."],
	],
	"second_window": [
		["DAMA", "The first district has water. I can hear them opening taps from here."],
		["RAY", "Then why is the water in Uncle's shop getting higher?"],
		["KING VARRUK", "One district. What about the other six? I ordered the intake reopened. Bring me the cassette and I can send you home."],
		["RAY", "You could have asked for help before you opened it."],
		["KING VARRUK", "I did. They brought me a plan that took twenty years."],
		["BRAKKA", "The reservoir fills faster with the regulator. He can see that for himself when the wells turn."],
		["RAY", "We shut the intake at the tower. I'll find my own way home."],
	],
	"crumbs_retry": [
		["BRAKKA", "Stay near the launcher. Wait until he lines up the dive, then send him breakfast."],
	],
	"tower_arrival": [
		["BRAKKA", "The tower keeps slipping into its earlier shape. Try T on the Walkman. The tape remembers both versions."],
		["RAY", "All right. Play the side with the floor on it."],
	],
	"moth_intro": [
		["RAY", "That shadow moved before the thing casting it."],
		["BRAKKA", "Dodge the shadow. When the Moth lands, match its era with T. If it looks solid, you can hit it."],
	],
	"clutch_meeting": [
		["KING VARRUK", "I can open your shop door from here. Give me the cassette and you'll be home before closing time."],
		["RAY", "And when the next street floods, whose shop will you put a door in?"],
		["KING VARRUK", "I have to give my people water."],
		["DAMA", "The first pumps are running. Open the other gates and the reservoir will supply them. I can stay to show you how."],
		["KING VARRUK", "I counted how many empty buckets came to the palace each morning. I can count how many leave full."],
		["BRAKKA", "Ray, find the clutch in the earlier tower. Once you pull it, the crossing will last about as long as the end of the song."],
		["RAY", "You could come and see the shop."],
		["BRAKKA", "Someone has to keep one hand on this lever. Go on. I'll see if I can record over the end after you get home."],
	],
	"shop_return": [
		["UNCLE", "Ray? I forgot my keys. Did the cassette work?"],
		["RAY", "Yeah. Can I keep this one?"],
		["UNCLE", "Sure. Just remember the grille when you leave."],
	],
	"last_recording": [
		["RAY", "Brakka? Can you hear me?"],
		["BRAKKA, ON TAPE", "Ray. If this got through, the window can still send a recording. No pipes open. Mum checked."],
		["BRAKKA, ON TAPE", "The reservoir filled this morning. Gorrin was first in line. The king stood there turning taps with Mum."],
		["BRAKKA, ON TAPE", "She says that's the important part. I was going to tell you the water tastes like a bucket."],
		["RAY", "I'll tell her you've got your priorities right."],
		["RAY", "When you find another tape, put your name on it."],
	],
	"ratchet_fitted": [
		["BRAKKA", "Rewind Ratchet fitted. Face the loose beam and hold Z to send it back to where it belongs."],
	],
	"moth_retry": [
		["BRAKKA", "Watch the shadow first. After it lands, match the Moth's era before you swing."],
	],
	"sample_tape": [
		["RAY", "Uncle's test deck. He records a few seconds of his own voice before he hands a repair back."],
		["RAY", "I always get the same recording. ‘Ray, sweep under the counter.’"],
	],
	"workshop_stamp": [
		["RAY", "Flintjaw Workshop. There's a little B over the old D."],
		["BRAKKA", "Mum let me add my initial when I could finish a job without borrowing her hands. I was very fast at carving a B."],
	],
	"factory_returns": [
		["RAY", "The returns bin has a bus token, a drain cover, and half a street sign. I used to wait for the bus under that sign."],
	],
	"freight_manifest": [
		["BRAKKA", "These wagons used to carry pipes out to the reservoir. Now they bring empty ration drums back from the city."],
	],
	"ration_notice": [
		["RAY", "‘First draw reserved for the palace.’ Somebody's scratched a tally underneath."],
		["BRAKKA", "That's how many days the queue's come back empty."],
	],
	"vault_invoice": [
		["RAY", "The crown sold a public pump to the dragon and spent the money on rent for the same pump."],
		["BRAKKA", "Oh good. You've worked out the auction."],
	],
	"first_water": [
		["DAMA", "Listen to the pipe. That hollow note is gone. Somebody's turning a tap on the other end."],
	],
	"tower_salvage": [
		["RAY", "They've catalogued a school badge as a bent crown. My school called it a bent badge."],
	],
	"return_grille": [
		["RAY", "The floor's dry under the counter. Same chipped tile, same pile of screws."],
	],
	"cinder_hub_intro": [
		["BRAKKA", "Cinder Ward. When the furnace ran, you could hear it from every shop on this street."],
		["RAY", "What's that line for?"],
		["BRAKKA", "Water. There was a line yesterday, too. Come on. The furnace entrance is up the east lane."],
	],
	"cinder_locked_cage": [
		["RAY", "Tool cage. The door's locked."],
		["BRAKKA", "The foreman kept the key in Stores, west side of the hall. He never trusted a kettle with a key."],
	],
	"cinder_basilisk_intro": [
		["BOILER BASILISK", "HSSS! NO UNAUTHORISED LUNCH BREAKS!"],
		["BRAKKA", "Open the furnace wheel and bait him onto the scorch marks. Or fire steam at the green bypass while he's winding up. That one's good for one shot."],
		["RAY", "Who designed the safety switch to aim the foreman?"],
		["BRAKKA", "Mum. There used to be two foremen."],
	],
	"cinder_coupling_found": [
		["RAY", "Quick-release coupling. Says 'experimental', then someone crossed that out and wrote 'mostly fine'."],
		["BRAKKA", "Mum's handwriting. Bring it to my bench after we forge your Pommel. It'll let you fire again sooner."],
	],
	"cinder_coupling_fitted": [
		["BRAKKA", "Try the trigger now. Less waiting between blasts. Same pressure."],
		["RAY", "Can I have a warranty?"],
		["BRAKKA", "You can have the tin."],
	],
	"cinder_bulkhead_locked": [
		["BRAKKA", "The boiler door needs both lines. Cooling feeds Supply. This wheel handles Return. Both lines power the freight lift too, once that trolley's out of the way."],
		["RAY", "There's a feed walk from Cooling. We don't have to go through the hall again."],
	],
	"cinder_depot_locked": [
		["BRAKKA", "We'll need the permanent Steam Pommel to shift that depot barrier. The borrowed tool won't do it."],
	],
	"cinder_fan_hint": [
		["RAY", "The fan blows me off the wheel before I can turn it."],
		["BRAKKA", "The trolley's beside a weighted plate. Park it on the plate and the fan should stop."],
	],
	"cinder_tool_hint": [
		["BRAKKA", "That wheel is seized. Borrow the pressure tool from the cage and blast it loose."],
	],
	"cinder_loan_tool": [
		["BRAKKA", "Pressure tool released. V to fire. Try it on the return wheel, the bulkhead trolley, and the salvage gantry."],
		["RAY", "Three jobs from one borrowed tool. The deposit must be terrible."],
		["BRAKKA", "Bring it to my bench if you want me to check that cassette player while we're nearby."],
	],
	"cinder_lunch_return": [
		["RATION VENDOR", "My lunch tin! I thought the foreman ate it."],
		["RAY", "It was locked in Stores."],
		["RATION VENDOR", "Emergency ration, he said. Here. Three pieces of bronze and something hot before you go back in."],
	],
	"cinder_vendor": [
		["RATION VENDOR", "Factory doors are open, pipes are empty. Stores key opens the tool cage. Cooling feeds the supply line. The boiler's at the far bulkhead."],
		["RATION VENDOR", "If you see my lunch tin in Stores, bring it back. The deposit on that tin cost more than the lunch."],
	],
	"cinder_vendor_after": [
		["RATION VENDOR", "That tin's staying under the counter from now on. You got the pipes going yet?"],
	],
	"cinder_stair_hint": [
		["RAY", "The Walkman's crackling like it did at the lift."],
		["BRAKKA", "Bring it to my bench once we've got the pressure tool. I can check the little tuning wheel against its gauge."],
	],
	"cinder_stair_unready": [
		["RAY", "I can almost hear footsteps where the stairs used to be."],
		["BRAKKA", "Let's tune the Walkman at the workshop first."],
	],
	"cinder_walkman_repair": [
		["BRAKKA", "The gauge is picking up the same pulse as your tape. I can tune the Walkman to it."],
		["BRAKKA", "Try T at the collapsed stair. If the old beam returns, see if you can catch it in its bracket."],
		["RAY", "I'll try that before I write off all your staircases."],
	],
	"cinder_pump_hint": [
		["BRAKKA", "This impeller needs more force than the borrowed tool can give it. A permanent fitting might get it moving."],
		["RAY", "And the shutter opens when it turns. I'll remember that."],
	],
	"cinder_pump_running": [
		["RAY", "The pump's turning. I can hear water under the square."],
		["BRAKKA", "The old pipes still work. Mum would want to see this."],
	],
	"cinder_forge": [
		["BRAKKA", "The Steam Pommel should clear the depot barrier. I tuned your Walkman to the same pulse as the pressure gauge."],
		["RAY", "Keep the freight tag. If we find another one, we'll know what to look for."],
		["BRAKKA", "We'll follow the rails. Check the old pump first if you want. The fitting should get it turning."],
	],
	"cinder_bench_hint": [
		["BRAKKA", "Catch your breath. The bench can wait. We need the boiler's pressure bladder and two scraps for a permanent fitting."],
	],
}
