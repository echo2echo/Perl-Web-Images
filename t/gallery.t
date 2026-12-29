use strict;
use warnings;
use Cwd qw(getcwd);
use File::Temp qw(tempdir);
use FindBin;
use Test::More;

my $root = "$FindBin::Bin/..";
my $cwd = getcwd();
my $dir = tempdir(CLEANUP => 1);
chdir $dir or die $!;
END { chdir $cwd if defined $cwd }

sub touch {
    open my $file, '>', shift or die $!;
    print $file 'fixture';
}

sub gallery {
    local $ENV{GALLERY_DIR} = $dir;
    local $ENV{GALLERY_URL} = 'https://example.org/gallery';
    local $ENV{QUERY_STRING} = shift;
    open my $cgi, '-|', $^X, "$root/perl-cgi-images.pl" or die $!;
    local $/;
    my $html = <$cgi>;
    close $cgi or die 'CGI failed';
    return $html;
}

mkdir 'clips' or die $!;
touch('thumb_01.JPG');
touch('02.MOV');
touch('poster_02.MOV.jpg');
touch('thumb_03.jpeg');
touch('04.mp4');
touch('thumb_05.png');
touch('thumb_06.jpg');
touch('clips/07 #&".WeBm');

my $first = gallery('');
is scalar(() = $first =~ /<(?:img|video) /g), 6, 'each photo or video takes one slot';
like $first, qr{href="https://example.org/gallery/01.JPG".*thumb_01.JPG.*02.MOV.*thumb_03.jpeg}s,
    'photos and videos sort by original path';
like $first, qr{<video [^>]*poster="https://example.org/gallery/poster_02.MOV.jpg"}, 'MOV poster';
like $first, qr{<video [^>]*src="https://example.org/gallery/04.mp4"}, 'video without poster';
like $first, qr{<a href="https://example.org/gallery/02.MOV">}, 'direct link to the original';
unlike $first, qr/07%20/, 'seventh entry is on the next sheet';

my $second = gallery('sheet=2');
is scalar(() = $second =~ /<(?:img|video) /g), 1, 'last sheet holds one item';
like $second, qr{src="https://example.org/gallery/clips/07%20%23%26%22.WeBm"},
    'nested paths and reserved characters are encoded';

SKIP: {
    skip 'FFmpeg is required for poster generation', 2
        unless grep { -x "$_/ffmpeg" } split /:/, $ENV{PATH};
    mkdir 'movie' or die $!;
    chdir 'movie' or die $!;
    mkdir 'Trip' or die $!;
    system('ffmpeg', '-loglevel', 'error', '-f', 'lavfi', '-i', 'color=size=64x48',
           '-frames:v', 1, '-c:v', 'mpeg4', 'Trip/short clip.MOV') == 0 or die 'fixture failed';
    is system($^X, "$root/resize_images.pl"), 0, 'thumbnail generator ran';
    ok -s 'Trip/poster_short clip.MOV.jpg', 'even a one-frame MOV gets a poster beside it';
}

done_testing;
