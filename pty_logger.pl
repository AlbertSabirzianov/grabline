use strict;
use warnings;
$| = 1;
my @buf;
my $log = $ARGV[0] or die;
while (my $line = <STDIN>) {
    my $clean = $line;
    $clean =~ s/\r//g;
    $clean = substr($clean, 0, 1000);
    $clean .= "\n" if substr($clean, -1) ne "\n";
    push @buf, $clean;
    shift @buf if @buf > 50;
    if (open(my $fh, ">", "$log.tmp")) {
        print $fh @buf;
        close($fh);
        rename("$log.tmp", $log);
    }
}
