SRCS = $(wildcard *.typ)
TMP = $(SRCS:.typ=.png)
IMGS = $(addprefix img/, $(TMP))

default: $(IMGS) $(LIBS)

img/%.png: %.typ
	typst compile $< $@ --ppi 200