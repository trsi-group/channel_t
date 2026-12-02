
#include <stdio.h>
#include <stdlib.h>
#include <errno.h>
#include <math.h>

#include <getopt.h>

int main( int argc, char *argv[] )
{
   const char default_keyword[] = ".byte";
   const char acme_keyword[] = "  !byte  ";
   const char *keyword = default_keyword;
   const char *header = 0;

   int elements  = 256;
   int max       = 255;
   int min       = 0;
   int opt       = 0;
   int ok        = 1;
   int debug     = 0;
   int offset    = 0;
   int pos       = 0;
   double result = 0.0;
   int iresult   = 0;
   int *data     = 0;
   int sprite    = 0;
   
   while ((opt = getopt(argc, argv, "a:dxhi:k:l:n:o:s")) != -1)
   {
      errno = 0;
      
      switch (opt)
      {
      case 'a':
         max = strtol( optarg, NULL, 0 );
         break;
      case 'i':
         min = strtol( optarg, NULL, 0 );
         break;
      case 'o':
         offset = strtol( optarg, NULL, 0 );
         break;
      case 'n':
         elements = strtol( optarg, NULL, 0 );
         break;
      case 'h':
         ok = 2;
         break;
      case 'l':
         header = optarg;
         break;
      case 'd':
         debug = 1;
         break;
      case 'k':
         keyword = optarg;
         break;
      case 'x':
         keyword = acme_keyword;
         break;
      case 's':
         sprite = 1;
         break;
      default:
         fprintf( stderr, "illegal option '%c'\n", opt );
         break;
      }
      
      if( errno )
      {
         perror( "wrong parameter value" );
         ok = 0;
      }
   }

   if( ok != 1 )
   {
      printf( "%s: sinus generator for 8-bit demos\n\n"
              "options:\n"
              "-h\tthis help\n"
              "-a #\tmAximum value (%d)\n"
              "-i #\tmInimum value (%d)\n"
              "-n #\tNumber of elements (%d)\n"
              "-o #\tOffset (%d)\n"
              "-k $\tKeyword for element (%s)\n"
              "-l $\tLeading header (%s)\n"
              "-s\tenable Atari 2600 VCS sprite mode\n"
              "-x\tacme-format keyword (!byte)\n"
              , argv[0], max, min, elements, offset, keyword, header ? header : "none" );
      return( ok == 2 );
   }
   
   data = (int*)malloc( sizeof(int) * elements );
   
   for( pos = 0; pos < elements; pos++ )
   {
      result = sin( (M_PI * 2.0) / elements * pos );
      iresult = ((result + 1.0) / 2.0) * (max-min+1) + min;
      if( iresult > max )
      {
         iresult = max;
      }
      data[pos] = iresult;
   }

   fprintf( stderr, "generating a table with %d elements using an offet of %d\n",
                    elements, offset );

   if( header )
   {
      puts( header );
      putchar( '\n' );
   }

   for( pos = 0; pos < elements; pos++ )
   {
      int i = pos + offset;
      int j = i - 1;
      while( i >= elements )
      {
         i -= elements;
      }
      while( i < 0 )
      {
         i += elements;
      }
      j = i - 1;
      while( j < 0 )
      {
         j += elements;
      }
      if( sprite )
      {
         j = data[j] - data[i];
         if( j < 0 )
         {
            j += 16;
         }
         j <<= 4;
         printf( "%s $%02x\n", keyword, (unsigned char)(j));
      }
      else
      {
         printf( "%s $%02x\n", keyword, (unsigned char)(data[i]) );
      }
   }
   
   return 0;
}
