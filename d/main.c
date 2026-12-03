#include <stdlib.h>

void fgemm(int m, int n, int k, float *A, float *B, float *C);

const int n = 1024; // The benchmark runs on a fixed size of work

int main( void ) {
  float *a = (float *) malloc(n * n * sizeof(float));
  float *b = (float *) malloc(n * n * sizeof(float));
  float *c = (float *) malloc(n * n * sizeof(float));

  // in this sitation n = m = k
  // Carry out the operation
  fgemm( n, n, n, a, b, c);

  // Free up the memory
  free( a );
  free( b );
  free( c );

  return 0;
}

