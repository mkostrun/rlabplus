Files created using the following command
```
gs -dSAFER -r600 -sDEVICE=pngalpha -o ${FILE}.png ${FILE}.pdf
```
doing it using _pdf2png_ may fail because of the image-magick security
policies on your system.
