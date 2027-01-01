The "main"
is all about the values for the 3 or 4 options, reading them from argument line
that's all it does, pretty much.

csvgetline is the workhorse of the dset reader.

the program has a system of internal commands which are executed according to the schedule file (option -f)
the functions for these are names cmd_etc()

I've imposed my style of naming structs with a _t at the end
standing of course for "type", his was a litle indistinct. COMMAND in caps? Not great.

"dataspace" allows for more than 1 dataset, mdsets perhaps?

in introducing the typedef dataset, to which I add a _t, he says
    A basic abstraction for storing and accessing data and metadata.
Abstraction? Why such florid language for a mere datastruct? Not merited.

"weight", I have not been so used to this type of variable but ut basically allows a weighting
for one observation of an input dataset
in the allig dset, some times a few or even 0 alligs are recorded
It seems silly to record an observation with 0 importance, but I admit it facilitates the data collector somewhat.
Essentially it records a potential observation, but one that yielded zero obs.


I was looking at the verbose output and wondering where the betas are. 
they appear at the end sure, but disguised as:

Maximum Likelihood Parameter Estimates
=======================================

so this badly done. the label looks as if it's about the inner workings for the ML, it's not.
these are the betas. of course i@m goign to change that.

However that's not the only problem. each parameter seems to have several entries, like
which one is the right one?

tabulate.
so this is not the usual meaning of arrange text in tabular form, it's a frequency-of-values exercise, in many ways, similar to the table() function in R.
Again it has to do with a strong premise on the data collecting side,
the datasets are not sanitised, we want to see how often a certain values appears for a certain variable
I'm not happy with this at all, my usual rquirement is to have the daatsets sanitised (beforehand).

This lies behind the need for this crosstab struct, the one that is required before the design matrix.
the tabulate and crosstab is an effort to organize the input dataset better.

He seems to add spurious functionality to the whole thing, to make it look more beefy. Maybe, or may be not.
One aspect of categorical vars is you have to find out how many there are, and finding the frequency of each
of its values (aka. levels)

>>>> Populations as rows.
His use of populations for the rows is one of my biggest gripes, but if you look at alligators in a lake
well, in fact, you would be led to talk about the population of an alligator in a particular lake.
So populations are groupings of observations, this comes out from the comments in code.
the observations are initially rows, but by the time of the design matrix
they devolve / collpase into their populations and the populations are rows.

There was an error with ingots: a domain error in the call to GSL's gamma_inc.
Now fixed, see "The ingots problem" below.


When you arrive at the UCLA you notice this direct variable coming up, the GRE and GPA are called direct
again yet another thing I have no idea about. 
Some of the UCLA IVs are floating point, the tabulate once again records the unique  iv combinations
and reckons how many coutns they have, which is predominantly 1.

>>> direct vs. indrect
Maarten Buis single sauthor paper "Direct and indirect effects in a logit model"
There is a variable X which has an effect on a variable Y, but part of this effect occurs through another variable Z. This indirect effect occurs because X influences Z which in turn influences Y. Within this framework, the effect of X on Y while controlling for Z is called the direct effect. 


>>> full rank center points
mentioned by him as not being covered.

>>> sequence of code.
main as usual is the first one. It examines the run option which is about printing stuff, debug slevels etc.
input_handler() is where processing begins.

Now the are differnt types of processing, not just the single mlelr/logreg. You can use the program to
do ancillary related stuff.
For that multipurpose aspect, there's a command_t struct which is related to the 7 or so purposes
and there's a unique function associated with this. So ultra elaborate.
interface.c has the command_t struct, it's a string, then functionptr call int_fp_v (v for void I think as it takes void)
and then another string. Not that big in fact.

Now where things are cute is that these functions are actually a minicommand language within the program. Go into the tests subfolder
to find the "recipes" there. the sequence of commands is very similar. "import" is first which locates the dataset, then ther could be a "weights"
a table a print and finally (at bloody last) the logreg, so not "mlelr" but "logreg" which of course is the core.

Actually these txt files are what he calls "batch mode" because blieve or not he has a interpreter going on: yes. With an mlelr prompt.

>>> alligators.
in the bks/linmodels folder I downloaded some docs related to this. It was 215 alligators whose stomachs they
opened up (oh how great) but the mlelr dset contains only 80.
Perhaps a subsampling. The paper does say this wasn't about causality. And in the test example food category is the depvar
and lake is indvar.
So t's not if you give us the fodd we'll tell you the lake, but tell us the lake and we'll tel you the food.

>>> the mlelr doc as it starts:
Consider a random variable Z that can take on one of two possible values.
Given a dataset with a total sample size of M , where each observation is
independent, Z can be considered as a column vector of M binomial random
variables Z_i . By convention, a value of 1 is used to indicate “success” and a
value of either 0 or 2 (but not both) is used to signify “failure.” To simplify
computational details of estimation, it is convenient to aggregate the data
such that each row represents one distinct combination of values of the independent variables. These rows are often referred to as “populations.” Let
N represent the total number of populations and let n be a column vector
with elements n_i representing
the number of observations in population i
where sum(n_i) = M , the total sample size.

Now, let Y be a column vector of length N where each element Y_i is a
random variable representing the number of successes of Z for population i.
Let the column vector y contain elements y i_representing the observed
counts of the number of successes for each population. Let π be a column
vector also of length N with elements π_i = P(Z_i = 1|i), i.e., the probability
of success for any given observation in (given) the ith population

So these is a bit garbled. What he means is Z_i is a bernouilli trial. 1 or 0 And Y is 
the corresponding Binomial, the sum of the 1's in Z.

OK ed this into Claude.

What he means by populations.What he means is groups of bernoulli trial observations. How grouped?
By the particula combination of indep variables. In alligators you could say, Lake and size, four lakes (levels)
two sizes (I think), that's 8 differnt combos, So you would have 8 "populations/ groups".

Despite working it out, I find it a very unsatisfactory word.


>>>
AS you yourself know and often preach, is that one must examine the data structs
of a program, so here is the principal mlelr one.

Actually NO, but it could be put in one. It's the argument list for mlelr
which is called when the command_t logreg is hit.

It contains the entire ... well, I'd like to put this is a struct.

int mlelr (
int J, /* number of different discrete values that y can take on. Number of levels basically */
int N, /* number of populations */
int K, /* number of columns in x */
double *n, /* population counts - length N */
double **y, /* dv counts - N rows and J-1 columns */
double **pi, /* probabilities - N rows and J-1 columns */
double **x,
/* design matrix - N rows and K+1 columns */
double *beta /* parameters - K+1 * J-1 rows */
double *xrange /* range of x - length K+1 */
){


>>> The ingots problem.
FIXED. ingots.dat used to fail with a domain error in GSL's gamma_inc.
The data is from Cox and Snell, Ch1, and it turned out to be fine. The bug was in mlelr.c.

The degrees of freedom for Test 1 (fitted vs. intercept-only) had a sign error:
    was:  (K * (J-1)) - J - 1     which is 0 for ingots (K=3, J=2), and GSL rejects that
    now:  (K - 1) * (J - 1)       which is 2 for ingots
It was wrong for the other datasets too, they just didn't crash: ucla 3 (should be 5), alligators 14 (should be 16).

There was a second bug in Test 1. The "intercept-only" log likelihood was really the one with all betas at 0,
intercept included, so the chi-square was too big. It's now worked out from the overall proportions of each
Y level. ucla went from 96.00 to 41.46, which is the published figure.

How to read ingots.dat: one row per outcome. r is 1 or 0, and n is how many ingots had that outcome
for that heat and soak. 19 heat/soak groups, so 38 rows, 12 ingots with r=1 and 375 with r=0.
r must not be the number of events: mlelr would take 0 to 4 as five separate categories.

The coefficients are for r=0, as the last level of Y is the omitted one. So the negative heat coefficient
means more heat makes r=1 more likely.

mlelr has a github dating from 2014 and there's an issue filed there exactly about this problem.



The three tests:
1) Alligators. This is quite easy. Convergence happens quickly
3) ucla - also easy enough, converges in 6 iterations (alligators takes 7), no hassle.
2) ingots - converges in 8 iterations. heat is significant (p = 0.0005), soak is not (p = 0.86).
Test 1: chi-square 11.64, df 2, p = 0.003.
MAX_ITER is back to the default 30. The modified dataset (ingots2) had r as the number of events, which is why
it needed 42 iterations. In the right layout it was the same as ingots.dat, so it's been deleted.


