# Horse running, after "Pelican on a bicycle, in 20KB"

A fork of [goodside/pelican-20k](https://github.com/goodside/pelican-20k) by Riley Goodside (MIT). The pelican and the bicycle are gone. There is a horse now.

> **Flashing lights:** the film has very fast cuts, especially from about 41 to 49 seconds.
> 
https://github.com/user-attachments/assets/2122fd97-8cab-4ac4-b885-f7f74237c9e4


The engine, music, scenery, art styles, black hole and packing tools are the original's. What changed, made by Claude at the user's request:

- **The horse** (`horse()` in `sh/common.glsl`): a bay with a blaze, mane, tail, scarf and, eventually, sunglasses. Still a formula, no 3D model.
- **The gallop** (`src/tl.glsl`): a transverse gallop, one stride per beat, solved with two-bone inverse kinematics. Hooves on the ground move at road speed, so they don't slide.
- **The opening doodle**, the coat and hair shading, close-up cameras and the scroller text.
- **Speed**: bounding tests around the horse, and flock data fetched once per pixel.
- `font.bin` gained the letters the new scroller needed.

## Rendering it at 1080p in Chrome

You need Chrome, Python 3, a C++ compiler and ffmpeg.

```
cd src
g++ -O2 wav.cpp -o wav
./wav audio.wav
python3 -m http.server -d web 8000
```

Open <http://localhost:8000/render.html>, click **Render**, and keep the tab visible until it saves `horse.h264`. Then:

```
ffmpeg -framerate 30 -i ~/Downloads/horse.h264 -i audio.wav \
  -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac -b:a 320k -shortest horse.mp4
```

The original's author estimates 15 minutes for a full render on an M1 Pro.

## Building the Linux program

```
sudo apt install g++ nasm python3 libgl-dev libx11-dev
cd src
g++ -O3 -march=native -ffast-math -fno-math-errno cm.cpp -o cm -pthread
chmod +x *.sh
./all.sh 0 1
```

This writes `src/tiny`: 20,317 bytes with GCC 13.3 (the original is 20,477). The packed file has not been run on a desktop yet; the video was drawn from an unpacked build of the same code.

See [docs/NOTES.md](docs/NOTES.md) for how the tools fit together, and the original README for how it fits in so little space.

## License

[MIT](LICENSE), copyright Riley Goodside for the original work.
