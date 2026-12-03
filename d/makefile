all: main.out

main.out: fgemm.o main.o
	gcc -Wall main.o fgemm.o -omain.out

fgemm.o: fgemm.s
	gcc -Wall -c fgemm.s -ofgemm.o

main.o: main.c
	gcc -Wall -c main.c -omain.o

clean:
	rm -f *.out *.o

# to convert to assembly
# gcc -Wall -S fgemm.c -ofgemm.s
