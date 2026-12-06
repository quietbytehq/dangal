"""Picture prompts for the arcade story, one per panel, from tools/story_source.py.
usage: python3 tools/story_prompts.py <out_dir>   (writes <fighter>.json: [{name, ref, prompt}])"""
import json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from story_source import S

NAME = {"rustam": "Rustam", "babasher": "Baba Sher", "tiago": "Tiago", "meilin": "Mei Lin", "jameel": "Jameel",
        "samandar": "Samandar", "finn": "Finn", "laxman": "Laxman", "buck": "Buck", "lekan": "Lekan"}
WHO = {"rustam": "Rustam, a young Persian street fighter", "babasher": "Baba Sher, a huge old white-bearded mountain wrestler",
       "tiago": "Tiago, a Brazilian jiu-jitsu fighter", "meilin": "Mei Lin, a young Chinese wushu master (a woman)",
       "jameel": "Jameel, a bearded Dagestani sambo fighter", "samandar": "Samandar, a turbaned Afghan fighter with a long shawl",
       "finn": "Finn, a red-bearded Irish bare-knuckle boxer", "laxman": "Laxman, an Indian office worker in sunglasses and a waistcoat",
       "buck": "Buck, a Texan cowboy with a lasso", "lekan": "Lekan, a Maasai warrior with a wooden staff"}
RIVAL = {"rustam": "babasher", "babasher": "rustam", "tiago": "jameel", "jameel": "tiago", "samandar": "buck",
         "buck": "samandar", "meilin": "laxman", "laxman": "meilin", "finn": "lekan", "lekan": "finn"}
PLACE = {"rustam": "inside a Persian hall of pink tiles and stained-glass windows, coloured light on a patterned carpet",
         "babasher": "in a Hunza mountain village square under snow peaks, with apricot trees and bunting",
         "tiago": "on a wooden boardwalk in the Brazilian rainforest at dusk",
         "meilin": "in a Chinese temple courtyard at sunset, with red lanterns and cherry blossom",
         "jameel": "in a stone mountain village in Dagestan with old watchtowers",
         "samandar": "on an old airfield outside Kabul, a wrecked plane and mountains behind",
         "finn": "on the windswept Cliffs of Moher above a grey Atlantic",
         "laxman": "on the stone steps of the ghats of Varanasi by the Ganges, with temples and a painted elephant",
         "buck": "on a Texas ranch at golden hour, with a red barn, a windmill and bulls in a corral",
         "lekan": "on the Maasai Mara savannah among acacia trees, with elephants in the distance"}
STYLE = ("Generate one image, 16:9 wide. A painted comic book panel: rich painterly colours, bold ink outlines, "
         "dramatic cinematic lighting, full of atmosphere. ")
NOTEXT = " No text, no speech bubbles, no captions, no lettering, no watermark, no panel borders."
# panels where a short piece of writing is part of the picture
WRITING = {("buck", "open1"): 'The only writing in the picture is on a wooden sign at the gate, which reads exactly "BANNED FOR LIFE".',
           ("buck", "open2"): 'The only writing in the picture is on a paper nailed to the door, which reads exactly "FINAL NOTICE".',
           ("buck", "open3"): 'The only writing in the picture is on the flyer, which reads exactly "THE DANGAL".',
           ("tiago", "open3"): 'The only writing in the picture is on the poster, which reads exactly "DANGAL".',
           ("finn", "end2"): 'The only writing in the picture is the name painted on the bow of the boat, which reads exactly "FAIR PLAY".'}


GLOSS = [("the Golden Mace", "the Golden Mace (an ornate golden wrestling mace, the champion's trophy)"),
         ("the Mace", "the Golden Mace (an ornate golden wrestling mace, the champion's trophy)"),
         ("the morshed", "the morshed (his old grey-bearded master)"),
         ("zurkhaneh", "zurkhaneh (a domed traditional Persian gymnasium hung with wooden exercise clubs)"),
         ("papakha", "papakha (a tall sheepskin hat)"), ("patu", "patu (long wool shawl)"),
         ("rungu", "rungu (carved wooden staff)"), ("adumu", "adumu (the Maasai jumping dance)"),
         ("buzkashi", "buzkashi (the Afghan horseback game)"), ("kalari", "kalari (the Indian martial art)"),
         ("the Dangal", "the Dangal (a great wrestling tournament)")]


def scene(text):
    """A caption as a picture brief: what is said aloud is dropped, what is seen stays."""
    t = re.sub(r"^App says[^.]*\.\s*", "", text)
    t = re.sub(r'\s*:\s*"[^"]*"', ".", t)          # he says: "..."  ->  he says.
    t = re.sub(r'\s*,?\s*"[^"]*"', "", t)
    t = re.sub(r"\s+([.,])", r"\1", t)
    t = re.sub(r"\.\.+", ".", t).strip()
    done = set()
    for word, full in GLOSS:
        if word in t and not any(word in d for d in done):
            t = t.replace(word, full, 1)
            done.add(full)
    return t


def jobs(fid):
    st, out, rv = S[fid], [], RIVAL[fid]
    def solo(key, text):
        with_rival = key.startswith("end") and NAME[rv] in text
        if with_rival:
            who = (f"Use the two characters from the reference image and keep each exactly as drawn there (face, hair, beard, "
                   f"headwear, clothes, colours): the one on the left of the reference is {WHO[fid]}, the one on the right is {WHO[rv]}. ")
            ref = f"{fid}_{rv}"
        else:
            who = (f"Use the character from the reference image and keep exactly that look (face, hair, beard, headwear, clothes, "
                   f"colours): {WHO[fid]}. No other fighter from the reference appears. ")
            ref = fid
        note = WRITING.get((fid, key), "")
        end = (" " + note + " No other text, no speech bubbles, no watermark, no panel borders.") if note else NOTEXT
        out.append({"name": f"{fid}/{key}", "ref": ref, "prompt": STYLE + who + "Scene: " + scene(text) + end})
    for i, t in enumerate(st["opening"]):
        solo(f"open{i + 1}", t)
    for other in st["order"]:
        who = (f"Use the two characters from the reference image and keep each exactly as drawn there (face, hair, beard, headwear, "
               f"clothes, colours): the one on the left of the reference is {WHO[fid]}, the one on the right is {WHO[other]}. ")
        sc = (f"{NAME[fid]} and {NAME[other]} confront each other {PLACE[other]}, the moment before they fight, "
              f"{NAME[fid]} on the left and {NAME[other]} on the right. Show this in their poses and faces: {scene(st['fights'][other])}")
        out.append({"name": f"{fid}/fight_{other}", "ref": f"{fid}_{other}", "prompt": STYLE + who + "Scene: " + sc + NOTEXT})
    for i, t in enumerate(st["ending"]):
        solo(f"end{i + 1}", t)
    return out


if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    n = 0
    for fid in S:
        j = jobs(fid)
        n += len(j)
        json.dump(j, open(f"{sys.argv[1]}/{fid}.json", "w"), ensure_ascii=False)
    print(n, "prompts")
