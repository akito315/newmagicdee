"""Create a clean Windows distribution using only the PCK and passive assets."""
from pathlib import Path
import argparse, hashlib, zipfile, zlib
src=Path(__file__).resolve().parent
root=src.parent

# These six files must match the original 0.6h deck byte for byte.
DECK={
    "grimoire-deck":"8456e0124af4de413b8cccfabde509bb24608a147a43b94d7dfff3e627e0a409",
    "wind-white-tiger":"f9c6b78b54a5bc2152ef46f718a39757524e08a1741b531cb72c0c5c7d82d3cf",
    "fire":"951448e6788772295d069b5ca7248b27a7d4d93800477393f772a39a6c7df080",
    "water":"d4ea45aab5bda542b488a82964188da1538adbccc7f3d072139f37710fa48e16",
    "earth":"002bd68159c773f067f4469c19fee249c7de1bd3c7b8cf16d71fbe92e46e39af",
    "wind":"3f0356199b651ff5343bc79f04ab317abc14c54b78a7af13d23218289e21e0ba",
}

def assets():
    stems="""gothic-relics star-vault chapter-gilt armoury miracles crescent-wall codex-tools masks seals sigils ruined-pass chapter-2 chapter-3 chapter-4 chapter-5 chapter-6
    raider archer void-bat void-wolf siege-ogre overlord invaders crown-clan crystal-clan
    flight-front flight-se flight-side flight-ne flight-back grounded
    title-lettering four-heroes-menu moon-keep void-court menu-relics grimoire-deck wind-white-tiger fire water earth wind siege-legends
    hero-skills cast-directions turret-heads puppet-gait puppeteer-conduct puppet-directions rune-snare palisade emplacements
    return-gate watchtower reliquary loot-relics device-sigils augment-sigils combo-crest combo-letters talent-relics treasury cancel-hand
    tempest-frost tempest-gale tempest-sand tempest-fire tempest-quake
    academy-arc academy-frost academy-mana academy-masonry academy-rampart
    academy-resonance academy-stride academy-surge academy-ward""".split()
    stems += [f"{part}-{n}" for part in ["volume","bloom","flow","crest"] for n in range(1,16)]
    stems += [f"{part}-{n}" for part in ["hero","specialty"] for n in range(4)]
    stems += [f"{hero}-{part}" for hero in ["apprentice","puppeteer","artificer","trap-mage"]
              for part in ["action","stride"]]
    return [f"{stem}.webp" for stem in stems]+["find-hand.png","assist-cast.png"]

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("template",type=Path, help="Godot 4.7.2 official windows_release_x86_64.exe")
    parser.add_argument("notices",type=Path, help="folder with LICENSE-Godot, COPYRIGHT-Godot.txt and OFL-Noto.txt")
    parser.add_argument("destination",type=Path)
    args=parser.parse_args()
    executable=args.template.read_bytes()
    if args.template.suffix==".deflate":
        executable=zlib.decompress(executable,-15)
    if hashlib.sha256(executable).hexdigest()!="d34d36f3be1a6c49c56525ae86469b92e4f417ddf0b43cf00dd80c385c4b0562":
        raise ValueError("Unexpected engine template")
    entries={"CastleMagic.exe":executable,"CastleMagic.pck":src/"dist/CastleMagic.pck",
             "dist/noto.otf":src/"dist/noto.otf","dist/vespers.otf":src/"dist/vespers.otf","dist/audio.json":src/"soundtrack.json",
             "README.txt":src/"PLAY.txt"}
    for medium in ("score.pcm","voices-en.pcm","voices-ja.pcm","invasion.ogv"):
        entries["dist/"+medium]=src/"dist"/medium
    for name in assets():entries["dist/assets/"+name]=root/"assets"/name
    for name in ["0.5g-elements.mp4","0.5g-spells.mp4"]:
        entries["dist/films/"+name]=root/"design"/name
    for name in ["LICENSE-Godot","COPYRIGHT-Godot.txt","OFL-Noto.txt"]:
        entries["licenses/"+name]=args.notices/name
    for name in ["voice-notices.txt","0.5b-audio.md","voice-source-hashes.json"]:
        entries["licenses/"+name]=root/"design"/name
    for name,resource in entries.items():
        if not isinstance(resource,bytes) and not resource.is_file():raise FileNotFoundError(resource)
    checksum=hashlib.sha256
    manifest=[]
    with zipfile.ZipFile(args.destination,"x",zipfile.ZIP_DEFLATED,compresslevel=6) as z:
        for name,resource in entries.items():
            data=resource if isinstance(resource,bytes) else resource.read_bytes()
            z.writestr("CastleMagic/"+name,data)
            manifest.append(checksum(data).hexdigest()+"  "+name)
        z.writestr("CastleMagic/SHA256SUMS.txt","\n".join(manifest)+"\n")
    with zipfile.ZipFile(args.destination) as z:
        if z.testzip() is not None:raise ValueError("Corrupt package")
        assert not any(n.lower().endswith((".js",".wasm",".mjs",".html")) or "qjs" in n.lower() for n in z.namelist())
        for k,expected in DECK.items():
            if checksum(z.read("CastleMagic/dist/assets/"+k+".webp")).hexdigest()!=expected:
                raise ValueError("Card graphics changed: "+k)
        print("Original 0.6h card sheet, tiger and all four emblems verified")
        print(len(z.namelist()),"entries,",args.destination.stat().st_size,"bytes")
    print(checksum(args.destination.read_bytes()).hexdigest())
if __name__=="__main__":main()
