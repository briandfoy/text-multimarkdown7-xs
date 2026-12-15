use strict;
use warnings;

# Write the expected output for t/30-corpus.t: a .html file next to
# each t/corpus/*/*.text with this module's output. Run it from the
# distribution directory after make, such as after updating the
# bundled library, then check the differences with git diff.
#
#	make
#	perl tools/make-corpus-html.pl

use lib qw(blib/lib blib/arch);
use File::Spec::Functions qw(catfile);
use Text::MultiMarkdown7::XS qw(multimarkdown7);

my $corpus = 't/corpus';
opendir my $cdh, $corpus or die "Could not open $corpus: $!";
my @dirs = sort grep { ! /\A\./ && -d catfile( $corpus, $_ ) } readdir $cdh;
closedir $cdh;

my $count = 0;
foreach my $dir ( @dirs ) {
	my $path = catfile( $corpus, $dir );
	opendir my $dh, $path or die "Could not open $path: $!";
	my @inputs = sort grep { /\.text\z/ } readdir $dh;
	closedir $dh;

	foreach my $input ( @inputs ) {
		my $file = catfile( $path, $input );
		open my $in, '<:raw', $file or die "Could not open $file: $!";
		my $text = do { local $/; <$in> };
		close $in;
		utf8::decode( $text ) or die "$file is not UTF-8\n";

		my $html = multimarkdown7( $text );
		utf8::encode( $html );

		( my $output = $file ) =~ s/\.text\z/.html/;
		open my $out, '>:raw', $output or die "Could not write $output: $!";
		print {$out} $html;
		close $out or die "Could not close $output: $!";
		$count++;
		}
	}

print "Wrote $count files\n";
