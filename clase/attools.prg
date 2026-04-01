Define Class ATResizer As Custom && or SESSION in VFP6 or better

  *****************************************************************************
  *!*                                                                       *!*
  *!* ATResizer 2.7a Complete solution to resize controls in VFP3 or better  *!*
  *!* Copyright (C) 2001  Arto Toikka.                                      *!*
  *!*                                                                       *!*
  *!*                                                                       *!*
  *!* This library is free software; you can redistribute it and/or         *!*
  *!* modify it under the terms of the GNU Library General Public           *!*
  *!* License as published by the Free Software Foundation; either          *!*
  *!* version 2 of the License, or any later version.                       *!*
  *!*                                                                       *!*
  *!* This library is distributed in the hope that it will be useful,       *!*
  *!* but WITHOUT ANY WARRANTY; without even the implied warranty of        *!*
  *!* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *!*
  *!* Library General Public License for more details.                      *!*
  *!*                                                                       *!*
  *!* You should have received a copy of the GNU Library General Public     *!*
  *!* License along with this library; if not, write to the                 *!*
  *!* Free Software Foundation, Inc., 59 Temple Place - Suite 330,          *!*
  *!* Boston, MA  02111-1307, USA. You can get it also at:                  *!*
  *!* http://www.gnu.org/copyleft/library.html#SEC3                         *!*
  *!*                                                                       *!*
  *!* Even this is under a license of GNU you can always send whatever      *!*
  *!* payment for a future development of this and other free tools to me,  *!*
  *!* but it's totally up to you.                                           *!*
  *!*                                                                       *!*
  *!* Arto Toikka                                                           *!*
  *!* Eestinkallio 1                                                        *!*
  *!* 02280 Espoo                                                           *!*
  *!* Finland                                                               *!*
  *!* at@mp.utu.net                                                         *!*
  *!* tel. +358 400 665566                                                  *!*
  *!* fax +358 9 8552367                                                    *!*
  *!*                                                                       *!*
  *****************************************************************************
  *!*
  *!* Credits to Fox*10^3 telling that this can be done and to Mr. Hank Fay for
  *!* and idea of Sticky.
  *!*
  *!* Works with VFP3 and better even if object hasn't
  *!* Addobject method! -> Most ActiveX can be resized
  *!* Without modifications. If you have to add code
  *!* to support your ActiveX Find text ACTIVEXRES and
  *!* ACTIVEXSAV.
  *!*
  *!* All dimensions can be AUTOMATICALLY saved
  *!* (MEM / DBF) to restore when form is next time opened.
  *!* MEM or DBF rather than INI or REG i.e. no Declare DLL mess.
  *!*
  *!*
  *!* Methods:
  *!* Resize(lnXPerCent, lnYPerCent) && Resize all controls in a form
  *!*                                && If manually resizing form, two
  *!*                                && optional parameters can be used:
  *!*                                && lnXPerCent and lnYPerCent
  *!*                                && With these you can resize form by
  *!*                                && percentage. If only one parameter is given
  *!*                                && other gets also its value.
  *!*                                && F.ex. 80 is 80% from current size,
  *!*                                && 100 is no resize, 150 is 150% from current etc.
  *!*                                && negative percentages are handled as positive values.
  *!*                                && If lIsometric = .T. and zooming out
  *!*                                &&   Both parameters get the value of the highest one.
  *!*                                &&   If zooming in Both parameters get
  *!*                                &&   the value of the lowest one.
  *!*                                &&
  *!*                                &&
  *!* ResetToDefault()               && Reset form and all controls to original sizes
  *!* NewX(nOriginalX)               && Returns new X-Coordinate to an object
  *!*                                && in resized form
  *!* NewY(nOriginalY)               && Returns new Y-Coordinate to an object
  *!*                                && in resized form
  *!*                                && Use NewX() and NewY() when you move object
  *!*                                && to a new place but dont know new coordinates
  *!*                                && in the resized form.
  *!*
  *!* SaveOriginalDimensions(Object) && If you add programmatically object after
  *!*                                && Resizer, save it dimensions with this function
  *!*                                && and then run Resize()
  *!*                                && I.e. Delayed instantiation
  *!* ShowResizeLogo(tlMode)         && Shows or hides Resize logo on the right bottom corner
  *!*                                && of Thisform tlMode = .T. or .F.
  *!*
  *!* Properties:
  *!* nDenominator                   && Denominator to calculate minimum form Width and
  *!*                                && Height from current values. 1, 2, 3 or 4 Default 3
  *!* lIsometric                     && Maintain original Width / Height proportion
  *!*                                && Default .T.
  *!* lShowResizeLogo                && Show Resize logo on the right bottom corner, Default .T.
  *!*                                && Do not use this. It is replaced with nShowResizeLogo
  *!* nShowResizeLogo                && Show Resize logo on the right bottom corner
  *!*                                && 0 = Don't show
  *!*                                && 1 = Show it
  *!*                                && 2 = Show it and right click it brings resizer window in front
  *!*                                && Default = 2
  *!*
  *!* nPerCentageMode                && If Parameters lnXPerCent, lnYPerCent are used
  *!*                                && in Thisform.Resizer.Resize(lnXPerCent, lnYPerCent)
  *!*                                && nPerCentageMode = 1 -> Percentage is calculated
  *!*                                && from original dimensions of the form
  *!*                                && nPerCentageMode = 2 (Default) -> percentage is calculated
  *!*                                && from restored dimensions of the form
  *!*                                && nPerCentageMode = 3 -> percentage is calculated
  *!*                                && from current dimensions of the form
  *!*
  *!* nStickyMode			         && Use "Sticky control" Default 0 Not Used
  *!*                                && 1 = Sticky read only at run-time
  *!*                                && 3 = Sticky can be changed at run-time
  *!*                                &&
  *!*                                && Sticky is used as
  *!*                                && Stick from Left, Stick from Top,
  *!*                                && Stick from Right and Stick from Bottom
  *!*                                &&
  *!*                                && You can think "Sticky" as two sheet of rubber
  *!*                                && A sheet on top of B sheet. Now if A sheet is not
  *!*                                && sticked to the B sheet it's Left, Top, Height or Width
  *!*                                && dimensions are not changed if B sheet is shrinked or
  *!*                                && or stretched. On the other hand if A sheet is sticked
  *!*                                && to the B sheet, shrinking or stretching B sheet
  *!*                                && has effect also to the dimensions of sheet A.
  *!*                                && F.ex. If A sheet is sticked from Top and Bottom
  *!*                                && It shrinks and stretches with sheet B vertically but
  *!*                                && not horoizontally.
  *!*                                &&
  *!*                                && Next table shows relations between Control (Sheet A)
  *!*                                && and it's Container (Sheet B) if Container is resized.
  *!*                                &&
  *!*                                &&
  *!*                                && L T R B      Control Dimensions / what is changed)
  *!*                                && Sticky FLAG  Left      Top      Height     Width
  *!*                                &&
  *!*                                && L T R B       X         X         X          X
  *!*                                && L T R _       X         X         0          X
  *!*                                && L T _ B       X         X         X          0
  *!*                                && L _ R B       X         X         0          X
  *!*                                && _ T R B       0         X         X          0
  *!*                                && L _ _ B       X         X         0          0
  *!*                                && L _ R _       X         0         0          X
  *!*                                && L T _ _       X         X         0          0
  *!*                                && _ T R _       X         X         0          0
  *!*                                && _ T _ B       0         X         X          0
  *!*                                && _ _ R B       X         X         0          0
  *!*                                && _ _ _ B       0         X         0          0
  *!*                                && _ _ R _       X         0         0          0
  *!*                                && _ T _ _       0         X         0          0
  *!*                                && L _ _ _       X         0         0          0
  *!*                                && _ _ _ _       0         0         0          0
  *!*                                &&
  *!*                                && L = Left Stick, T = Top Stick, R = Right Stick and
  *!*                                && B = Bottom Stick. X indicates that resizing the Container
  *!*                                && has effect also to the dimension of control
  *!*                                &&
  *!*                                && But this is not all.
  *!*                                &&
  *!*                                && If nStickyMode = 0 (not used, it's easy). Even if
  *!*                                && nStickyMode = 1 it's easy, but if nStickyMode = 2
  *!*                                && things get little bit more complicated. Normally
  *!*                                && st the very beginning, resizer object saves all original
  *!*                                && dimensions of the parent container (form) and for all
  *!*                                && containers and controls in it. When parent container
  *!*                                && (form) is resized all original dimensions are multiplied
  *!*                                && with width ratio and height ratio. Ratios are calculated from
  *!*                                && new width and height of the parent container (form)
  *!*                                && by dividing new form width/height with original form
  *!*                                && width/height.
  *!*                                &&
  *!*                                && If nStickyMode = 2 AND Sticky FLAG is changed during
  *!*                                && the run-time, this method is not eligible. In this
  *!*                                && situation NEW dimesions must calculated by
  *!*                                && multipying CURRENT (before resizing) dimensions with
  *!*                                && width and height ratio. These ratios are caclulate by dividing
  *!*                                && CURRENT (before resizing) parent control (form) width and height
  *!*                                && with NEW (after resizing) width and height of the form.
  *!*                                &&
  *!*                                && Because of the new ratio is based on an old one which is based
  *!*                                && on an old one etc. and all ratios CAN be rounded this method
  *!*                                && MAY create some rough estimations.
  *!*                                && nStickyMode = 2 IS NOT RECOMMENDED.
  *!*                                &&
  *!* lStickLeft                     && Stick All controls to the Left of it's parent Default .F.
  *!* lStickTop                      && Stick All controls to the Top of it's parent Default .F.
  *!* lStickRight                    && Stick All controls to the Right of it's parent Default .F.
  *!* lStickBottom                   && Stick All controls to the Bottom of it's parent Default .F.
  *!* lResizeFontSize                && Allow font resize. Default .T.
  *!* nMinFontSize                   && > 4. Default 4
  *!* lResizeMargin                  && Default .T. (ComboBox, EditBox, Spinner, TextBox)
  *!* lResizeLineBorderWidth         && Allow Line Width resize. Default .F.
  *!* lResizeShapeBorderWidth        && Allow Shape BorderWidth resize. Default .F.
  *!* lResizeDrawWidth               && Allow to resize DrawWidth (f.ex circle). Default .F.
  *!* lResizeGridLineWidth           && Allow to resize Grid line width, Default .F.
  *!* lResizeDynamicFontSize         && Allow dynamic font resize. Default .T.
  *!* nMinDynamicFontSize            && > 4. Default 4
  *!* lResizeGridHeaderHeight        && Default .T.
  *!* lResizeGridColumnWidth         && Default .T.
  *!* lResizeGridRowHeight           && Default .T.
  *!* lResizeGridHighlightRowLineWidth  && Default T
  *!*                                &&
  *!* cSeparator	                 && After this separator are FLAGS specified for the
  *!*                                && Container / Control. These flags
  *!*                                && OVERWRITES above same named global values.
  *!*                                &&
  *!*                                && Flag numbers are                    Value
  *!*                                &&  1      = Stick Left                 T or F (otherwise Resizer value)
  *!*                                &&  2      = Stick Top                  T or F (otherwise Resizer value)
  *!*                                &&  3      = Stick Right                T or F (otherwise Resizer value)
  *!*                                &&  4      = Stick Bottom               T or F (otherwise Resizer value)
  *!*                                &&  5      = lResizeFontSize            T or F (otherwise Resizer value)
  *!*                                &&  6 - 7  = nMinFontSize              04 - 14 (otherwise Resizer value)
  *!*                                &&  8      = lResizeMargin              T or F (otherwise Resizer value)
  *!*                                &&  9      = lResizeLineBorderWidth     T or F (otherwise Resizer value)
  *!*                                && 10      = lResizeShapeBorderWidth    T or F (otherwise Resizer value)
  *!*                                && 11      = lResizeDrawWidth           T or F (otherwise Resizer value)
  *!*                                && 12      = lResizeGridLineWidth       T or F (otherwise Resizer value)
  *!*                                && 13      = lResizeDynamicFontSize     T or F (otherwise Resizer value)
  *!*                                && 14 - 15 = nMinDynamicFontSize       04 - 14 (otherwise Resizer value)
  *!*                                && 16      = lResizeGridHeaderHeight    T or F (otherwise Resizer value)
  *!*                                && 17      = lResizeGridColumnWidth     T or F (otherwise Resizer value)
  *!*                                && 18      = lResizeGridRowHeight       T or F (otherwise Resizer value)
  *!*                                && 19      = lResizeGridHighlightRowLineWidth  T or F (otherwise Resizer value)
  *!*                                && 20      = Reserved for the fututre use
  *!*                                && 21      = Reserved for the fututre use
  *!*                                && 22      = Reserved for the fututre use
  *!*                                && 23      = Reserved for the fututre use
  *!*                                && 24      = Reserved for the fututre use
  *!*                                && 25      = Reserved for the fututre use
  *!*
  *!* cSeparatorProperty             && Name of the property where to look FLAGS
  *!*                                && definition. (f.ex Comment, Tag ...)
  *!*                                && Default Tag.
  *!*                                && Add cSeparator and Flags to the end of
  *!*                                && cSeparatorProperty (Tag in this case)
  *!*                                && Flags are looked with RAT().
  *!*                                && Now you can also have own comments
  *!*                                && In the beginning of Property.
  *!*
  *!* nShowInfo                      && Show form dimensions before and after resizing
  *!*                                && Default 0, no show, 1 = Wait window, 2 = Messagbox
  *!*
  *!* EXAMPLE
  *!* You should use this object in your form's init event as:
  *!*
  *!*   VFP3 - VFP5:
  *!*   IF AT('ATTOOLS',UPPER(SET('PROCEDURE'))) = 0
  *!*     SET PROCEDURE TO ATTOOLS ADDITIVE
  *!*   ENDIF
  *!*   This.AddObject('Resizer', 'ATResizer', lParam1, nParam2, cParam3, cParam4)
  *!*
  *!*   VFP6 or newer:
  *!*   This.NewObject('Resizer','ATResizer','attools.prg',, lParam1, nParam2, cParam3, cParam4)
  *!*
  *!*
  *!*   Where lParam1 = .T. Restore last dimensions / Save new dimensions
  *!*         lParam1 = .F. Use Original Size / Do not save new dimensions (Default)
  *!*         nParam2 = 0   Use MEM file to save / Restore from (Default)
  *!*         nParam2 # 0   Use DBF to save  / Restore from
  *!*         cParam3       Save(Restore file name (Default Atresizer)
  *!*         cParam4       Save to/Restore From MEM meory variable prefix (Default _AT_)
  *!*                       Form dimensions are saved to /Restore from
  *!*                       Prefix+FormName memory variable
  *!*                       f.ex. Form frmCustomer1 dimensions (Left, Top, Width, Height)
  *!*                       are Saved to/Restored from (if prefix is _AT_)
  *!*                       _AT_frmCustomer1 memory variable.
  *!*                       Use prefix that totally separates it from other memory variables.
  *!*
  *!*        cParam3 file is saved to the environment variable WINDIR directory.
  *!*        If WINDIR not exist, it is saved to SYS(5)+CURDIR() directory.
  *!*
  *!*   For more info look at your VFP manual or help file for Addobject() and Newobject()
  *!*
  *!*   Use following properties if needed:
  *!*   This.Resizer.nDenominator = 3               && Denominator to calculate
  *!*                                               && minimum form Width and Height. Default 3
  *!*   This.Resizer.lIsometric = .T.               && Maintain original Width / Height proportion
  *!*                                               && Default .T.
  *!*   This.Resizer.lShowResizeLogo = .T.          && Show Resize logo on the right bottom corner, Default .T.
  *!*                                               && Do not use this. It is replaced with nShowResizeLogo
  *!*   This.nShowResizeLogo                        && Show Resize logo on the right bottom corner
  *!*                                               && 0 = Don't show
  *!*                                               && 1 = Show it
  *!*                                               && 2 = Show it and right click it brings resizer window in front
  *!*                                               && Default = 2
  *!*
  *!*   This.Resizer.lLogoRightClick = .T.          && Show Resize window when right clicking logo, Default .T.
  *!*
  *!*   This.Resizer.nPerCentageMode = 2            && If Parameters lnXPerCent, lnYPerCent are used
  *!*                                               && in Thisform.Resizer.Resize(lnXPerCent, lnYPerCent)
  *!*                                               && nPerCentageMode = 1 -> Percentage is calculated
  *!*                                               && from original dimensions of the form
  *!*                                               && nPerCentageMode = 2 (Default) -> percentage is calculated
  *!*                                               && from restored dimensions of the form
  *!*                                               && nPerCentageMode = 3 -> percentage is calculated
  *!*                                               && from current dimensions of the form
  *!*
  *!*   This.Resizer.nStickyMode					&& Use "Sticky control" Default 0 Not Used
  *!*                                               && 1 = Sticky read only at run-time
  *!*                                               && 3 = Sticky can be changed at run-time
  *!*   This.Resizer.lStickLeft                     && Stick All controls to the Left of it's parent Default .T.
  *!*   This.Resizer.lStickTop                      && Stick All controls to the Top of it's parent Default .T.
  *!*   This.Resizer.lStickRight                    && Stick All controls to the Right of it's parent Default .T.
  *!*   This.Resizer.lStickBottom                   && Stick All controls to the Bottom of it's parent Default .T.
  *!*   This.Resizer.lResizeFontSize = .T.          && As it says. Default .T.
  *!*   This.Resizer.nMinFontSize = 4               && Not smaller than 4. Default 4
  *!*   This.lResizeMargin = .T.                    && Margin in ComboBox, EditBox, Spinner, TextBox
  *!*   This.Resizer.lResizeLineBorderWidth = .F.   && Allow Line Width resize. Default .F.
  *!*   This.Resizer.lResizeShapeBorderWidth = .F.  && Allow Shape BorderWidth resize. Default .F.
  *!*   This.Resizer.lResizeDrawWidth = .F.         && Allow to resize DrawWidth (f.ex circle). Default .F.
  *!*   This.Resizer.lResizeGridLineWidth = .F.     && Allow to resize Grid line width, Default .F.
  *!*   This.Resizer.lResizeDynamicFontSize = .T.   && Allow dynamic font resize. Default .T.
  *!*   This.Resizer.nMinDynamicFontSize = 4        && > 4. Default 4
  *!*   This.lResizeGridHeaderHeight = .T.          &&
  *!*   This.lResizeGridColumnWidth = .T.           &&
  *!*   This.lResizeGridRowHeight = .T.             &&
  *!*   This.lResizeGridHighlightRowLineWidth = .T. &&
  *!*
  *!*   This.Resizer.nShowInfo = 0                  && Show form dimensions before and after resizing
  *!*                                               && Default 0, no show, 1 = WAit window, 2 = Messagbox
  *!*
  *!*   This.Resizer.cSeparator	= '^^^^'            && After this ALLTR(separator), FLAGS are looked for
  *!*                                               && INDIVIDUAL Container / Control (From &cSeparatorProperty).
  *!*                                               && These flags OVERWRITES above same named global values.
  *!*                                               && Default ^^^^
  *!*                                               &&
  *!*                                               && Flag numbers are                    Value
  *!*                                               &&  1      = Stick Left                 T or F (otherwise Resizer value)
  *!*                                               &&  2      = Stick Top                  T or F (otherwise Resizer value)
  *!*                                               &&  3      = Stick Right                T or F (otherwise Resizer value)
  *!*                                               &&  4      = Stick Bottom               T or F (otherwise Resizer value)
  *!*                                               &&  5      = lResizeFontSize            T or F (otherwise Resizer value)
  *!*                                               &&  6 - 7  = nMinFontSize              04 - 14 (otherwise Resizer value)
  *!*                                               &&  8      = lResizeMargin              T or F (otherwise Resizer value)
  *!*                                               &&  9      = lResizeLineBorderWidth     T or F (otherwise Resizer value)
  *!*                                               && 10      = lResizeShapeBorderWidth    T or F (otherwise Resizer value)
  *!*                                               && 11      = lResizeDrawWidth           T or F (otherwise Resizer value)
  *!*                                               && 12      = lResizeGridLineWidth       T or F (otherwise Resizer value)
  *!*                                               && 13      = lResizeDynamicFontSize     T or F (otherwise Resizer value)
  *!*                                               && 14 - 15 = nMinDynamicFontSize       04 - 14 (otherwise Resizer value)
  *!*                                               && 16      = lResizeGridHeaderHeight    T or F (otherwise Resizer value)
  *!*                                               && 17      = lResizeGridColumnWidth     T or F (otherwise Resizer value)
  *!*                                               && 18      = lResizeGridRowHeight       T or F (otherwise Resizer value)
  *!*                                               && 19      = lResizeGridHighlightRowLineWidth  T or F (otherwise Resizer value)
  *!*                                               && 20      = Reserved for the fututre use
  *!*                                               && 21      = Reserved for the fututre use
  *!*                                               && 22      = Reserved for the fututre use
  *!*                                               && 23      = Reserved for the fututre use
  *!*                                               && 24      = Reserved for the fututre use
  *!*                                               && 25      = Reserved for the fututre use
  *!*
  *!* This.Resizer.cSeparatorProperty = 'Tag'       && Name of the property where to look FLAGS
  *!*                                               && definition. (f.ex Comment, Tag ...)
  *!*                                               && Default Tag
  *!* Example to use Separator (in this case Tag property) add string
  *!*   ^^^^TFFF_05F_________
  *!*
  *!* Sticky Left = .T., Other stickys .F., Fontsize Resize lResizeFont value,
  *!* minimun font size 5, do not resize line border with and others are
  *!* defined globally TO THIS SPECIFIC CONTROL. (instead of _ every other
  *!* ascii character can be used (but no T,F or 0-9 in fontsize)
  *!*
  *!* Then add following code into your form's Resize event
  *!*
  *!*  This.Resizer.Resize()
  *!*
  *!*
  *!* ************** DELAYED INSTANTIATION ****************
  *!* If you add f.ex object oAAA after resizer run following methods:
  *!*   Thisform.Resizer.SaveOriginalDimensions(oAAA)
  *!*   Thisform.Resizer.Resize()
  *!*
  *!*
  *!* Last modified:
  *!* 01/23/2001  VFP5 Support added
  *!* 01/27/2001  Support to ActiveX and other objects that doesn't have ADDPROPERTY() method added.
  *!* 01/28/2001  Parameters nXPerCent, nYPerCent to resize added. Percentage to resize
  *!*             80 is 80% from current size, 100 is no resize, 150 is 150% from current etc.
  *!*             negative percentages are handled as positive values.
  *!* 01/28/2001  nShowInfo property added
  *!* 01/28/2001  ERROR event added
  *!* 01/29/2001  INT() added for rounding errors
  *!* 02/12/2001  Stick added
  *!* 03/03/2001  Save to / Restore from INI/REG changed to MEM/DBF for to not mess with
  *!*             user defined Declare DLLs.
  *!* 03/17/2001  Demo added
  *!* 03/17/2001  Type('m.toControl.BaseClass') == 'C' added to support ActiveX
  *!* 03/26/2001  If lIsomteric = .t. form dimensions didn't restore correctly. Fixed
  *!* 03/26/2001  nPerCentageMode variable added to control percentage resizing
  *!* 03/26/2001  all PEMSTATUS(,5) for an ActiveX (Size, Radius, Diameter) changed to Type()
  *!*             because some applications can use those also as a method.
  *!* 06/10/2001  Method check added. Method with name like size etc. is now ignored
  *!* 07/07/2001  Right click on resizer logo (right down corner) gets
  *!*             resizer window open. Right click on resizer window switch large
  *!*             resizer window on / off.
  *!*
  *!* 07/08/2001  variable lShowResizeLogo is obsolete. Use nShowResizeLogo instead
  *!* 07/08/2001  Right click on resizer window switch large resizer window on / off.
  *!*             removed for obsolete
  *!' 07/08/2001  resizer window is resizable now too!!!
  *!* 07/08/2001  SaveOriginalDimensions doesn't add to the array if cell already exist in array
  *!*             (this is for VFP3 - VFP 5)
  *!* 07/08/2001  If .MEM file is used to save/restore form dimensions
  *!*             only the last form in process get saved (others are overwritten)
  *!*             FIXED.
  *!* 07/08/2001  If form resizer parameters (like fontsize etc.) are changed in runtime
  *!*             they are now saved and used when form is next opened!!!
  *!*             NOTE: These values are used per each control if m.cSeparatorProperty
  *!*             property of the control doesn't overwrite them
  *!*             NOTE: If you make changes in "Right click resizer logo form"
  *!*             (checkboxes and first two spinner on the right) these values are
  *!*             saved and restored when form is next launched!!
  *!* 07/10/2001  This is cool! Changing form properties in LOGO RIGHT CLICK WINDOW
  *!*             affects instantly to the parent form.
  *!*
  *!*
  *!* Notes:      Please if you have any wishes or improvments (or bugs??), e-mail me.
  *!*
  *!*
  *!****************************************************************************

  *!* Properties for this class

  m.nDenominator = 3               && To calculate min form Width and Height
  m.lIsometric = .T.               && Maintain original Width / Height proportion
  m.lShowResizeLogo = .T.          && Show Resize logo on the right bottom corner, Default .T.
  *!*                              && Do not use this. It is replaced with nShowResizeLogo
  m.nShowResizeLogo = 2            && Show Resize logo on the right bottom corner
  *!*                              && 0 = Don't show
  *!*                              && 1 = Show it
  *!*                              && 2 = Show it and right click it brings resizer window in front
  *!*                              && Default = 2
  m.nPerCentageMode = 2            && If Parameters lnXPerCent, lnYPerCent are used
  *                                && in Thisform.Resizer.Resize(lnXPerCent, lnYPerCent)
  *                                && nPerCentageMode = 1 -> Percentage is calculated
  *                                && from original dimensions of the form
  *                                && nPerCentageMode = 2 (Default) -> percentage is calculated
  *                                && from restored dimensions of the form
  *                                && nPerCentageMode = 3 -> percentage is calculated
  *                                && from current dimensions of the form
  m.nStickyMode = 0                && Is sticky used. 0 = Not in use
  m.lStickLeft = .T.               && Stick All controls to the Left of it's parent Default .T.
  m.lStickTop = .T.                && Stick All controls to the Top of it's parent Default .T.
  m.lStickRight = .T.              && Stick All controls to the Right of it's parent Default .T.
  m.lStickBottom = .T.             && Stick All controls to the Bottom of it's parent Default .T.
  m.lResizeFontSize = .T.          && Allow font resize. Default .T.
  m.nMinFontSize = 4               && > 4. Default 4
  m.lResizeMargin = .T.            && Default .T. ComboBox, EditBox, Spinner, TextBox
  m.lResizeLineBorderWidth = .F.   && Allow Line Width resize. Default .F.
  m.lResizeShapeBorderWidth = .F.  && Allow Shape BorderWidth resize. Default .F.
  m.lResizeDrawWidth = .F.         && Allow to resize DrawWidth (f.ex circle)
  m.lResizeGridLineWidth = .F.     && Allow to resize Grid line width, Default .F.
  m.lResizeDynamicFontSize = .T.   && Allow grid column dynamic font resize. Default .T.
  m.nMinDynamicFontSize = 4        && > 4. Default 4
  m.lResizeGridHeaderHeight = .T.  && Default .T.
  m.lResizeGridColumnWidth = .T.   && Default .T.
  m.lResizeGridRowHeight = .T.     && Default .T.
  m.lResizeGridHighlightRowLineWidth  = .T. && Default .T.

  m.nShowInfo = 0                  && Show form dimensions before and after resizing
  *                                && Default 0, no show, 1 = WAit window, 2 = Messagbox
  m.cSeparator = '^^^^'            && After this separator FLAGS are looked for
  m.cSeparatorProperty = 'Tag'     && Property where to look flags

  Protected cOriginalFlags
  m.cOriginalFlags = ""            && Flags from &cSeparatorProperty / defauit values

  Protected lVFP5  && VFP5 is handled differently because here are some functions
  *                && used that doesn't work in VFP5

  m.lVFP5 = Iif(Val(Alltrim(Strtran(Upper(Version()),'VISUAL FOXPRO',''))) < 6,.T.,.F.)

  Protected nADimX  && Row counter for aDimensions, needed only in VFP
  m.nADimX = 1

  Protected aDimensions(1,2)        && If VFP3-5 saves original dimensions into this array

  * Protected nOriginalFormWidth    && This.Parent i.e form Original Width
  * Protected nOriginalFormHeight   && This.Parent i.e form Original Height

  m.nOriginalFormWidth = 0          && This.Parent i.e form Original Width
  m.nOriginalFormHeight = 0         && This.Parent i.e form Original Height

  Protected lOriginalFormMaxButton  && Not used in VFP5
  Protected nBaseFormHeight		    && This is parent form current Height (used for Height ratio)
  Protected nBaseFormWidth          && This is parent form current Width (used for Width ratio)
  Protected nRestoredFormWidth      && This.Parent i.e form Width after restoring form dimensions
  Protected nRestoredFormHeight     && This.Parent i.e form Height after restoring form dimensions

  Protected nReseting
  m.nReseting = 0                   && CHeck if reseting form to 1 = original size, 2 = restored size

  Protected lProcessing
  m.lProcessing = .F.		 && Resizer is processing

  Protected nFormWidthBeforeResize
  m.nFormWidthBeforeResize = 0

  Protected nFormHeightBeforeResize
  m.nFormHeightBeforeResize = 0

  Protected nResizedWidth  && Form Width after resize
  m.nResizedWidth = 0

  Protected nResizedHeight  && Form Height before resize
  m.nResizedHeight = 0

  Protected lResizePerCent  && User want to resizer form by percentage
  m.lResizePerCent = .F.

  Protected nXPerCent  && Percentage/100 to resize X
  m.nXPerCent = 1

  Protected nYPerCent  && Percentage/100 to resize Y
  m.nYPerCent = 1

  *!* Save/Restore Dimensions
  Protected lSaveFormDimensions
  m.lSaveFormDimensions = .F.

  *!* Save / Restore dimensions variables
  *!* 0 MEM, other DBF
  Protected cSaveTo
  m.nSaveTo = 0

  Protected cMySystemDir
  *!* Sorry one VFP6 code slipped here ADDBS()
  * m.cMySystemDir = ;
  *   IIF(Len(Addbs(Getenv('WINDIR')))=1,Sys(5)+Curdir(),Addbs(Getenv('WINDIR')))

  *!* This line is supported by VFP3 and VFP5 too.
  m.cMySystemDir = ;
    IIF(Len(Getenv('WINDIR'))=0,Sys(5)+Curdir()+;
    IIF(!Right(Curdir(),1)=='\','\',''),;
    Getenv('WINDIR')+Iif(!Right(Getenv('WINDIR'),1)=='\','\',''))

  Protected cDimensionFileName
  m.cDimensionFileName = 'Atresizer'

  Protected cFormMemPreFix
  m.cFormMemPreFix = '_AT_'

  *!* Variables for an error procedure
  *!* Reserved for a future use
  Protected lhaderror
  m.lhaderror = .F.

  Protected cResizeLogoName
  m.cResizeLogoName = ''

  Protected Procedure Init
    Lparam tlParam1, tnParam2, tcParam3, tcParam4

    *!* Init
    If PCOUNT() > 0
      *!* Save/restore form dimensions
      If Type('m.tlParam1') # 'L'
        m.tlParam1 = .F.
      Endif
      This.lSaveFormDimensions = m.tlParam1

      *!* Save to/RestoreFrom MEM/DBF
      If Type('m.tnParam2') # 'N'
        m.tnParam2 = 0
      Endif
      This.nSaveTo = m.tnParam2

      *!* Save to/RestoreFrom MEM/DBF file name
      If Type('m.tcParam3') = 'C' And ;
          !Empty(m.tcParam3)
        This.cDimensionFileName = Allt(m.tcParam3)
      Endif

      *!* Save to/RestoreFrom MEM meory variable prefix
      If Type('m.tcParam4') = 'C' And ;
          !Empty(m.tcParam4)
        This.cFormMemPreFix = Allt(m.tcParam4)
      Endif

    Endif

    *!* Show Resizer logo
    If This.nShowResizeLogo > 0
      If Empty(This.cResizeLogoName)
        This.ShowResizeLogo(.T.)
      Endif
    Else
      If !Empty(This.cResizeLogoName)
        This.ShowResizeLogo(.F.)
      Endif
    Endif

    Local ;
      loControl

    With Thisform

      *!* Saving Parent form dimensions
      This.nOriginalFormWidth = Int(.Width)
      This.nOriginalFormHeight = Int(.Height)
      This.lOriginalFormMaxButton = .MaxButton

      *!* Get default values for form restored dimensions
      *!* These values are used for reseting to restored dimensions
      *!* Look m.lPerCentageFromOriginal variable for more info.
      This.nRestoredFormWidth = Int(.Width)      && This.Parent i.e form Width after restoring form dimensions
      This.nRestoredFormHeight = Int(.Height)    && This.Parent i.e form Height after restoring form dimensions

      *!* .AddProperty can't use in VFP5
      *!* so we use above protected properties for parent form original dimensions
      *  .AddProperty('nOriginalHeight', .Height)
      *  .AddProperty('nOriginalWidth', .Width)
      *  .AddProperty('lOriginalMaxButton', .MaxButton)

      *!* Set a minimun Width and Height to avoid grid and pageframe errors
      .MinWidth = Int(.Width/This.nDenominator)
      .MinHeight = Int(.Height/This.nDenominator)

      This.nResizedWidth = Int(.Width)
      This.nResizedHeight = Int(.Height)

      If This.lIsometric
        .MaxButton = .F.
      Endif

      *!* Saving all possible dimensions for form control and beneath.
      For Each m.loControl In .Controls
        *!* Save all control original dimensions
        *!* AND reads contents of &cSeparatorProperty
        *!*
        This.SaveOriginalDimensions(loControl)
      Endfor

      *!* Restore dimensions
      Local ;
        llDimSaved, ;
        llIsometric

      If This.lSaveFormDimensions

        *!* First check that dimensions are saved

        If This.nSaveTo = 0
          *!* ATResizer.MEM

          If File(This.cMySystemDir+This.cDimensionFileName+'.mem')
            Restore From (This.cMySystemDir+This.cDimensionFileName+'.mem') Additive
            If Type(This.cFormMemPreFix+.Name) = 'C'

              *!* Get dimensions from memory
              Local ;
                lcDimVar, ;
                lcSeparatorData

              m.llDimSaved = .T.
              m.lcDimVar = This.cFormMemPreFix+.Name
              m.lcDimVar = &lcDimVar

              m.lcSeparatorData = This.cSeparatorProperty

              .Left = Val(Left(m.lcDimVar,At(',',m.lcDimVar)-1))
              .Top = Val(Substr(m.lcDimVar,At(',',m.lcDimVar,1)+1,;
                AT(',',m.lcDimVar,2)-At(',',m.lcDimVar,1)-1))
              .Width = Val(Substr(m.lcDimVar,At(',',m.lcDimVar,2)+1,;
                AT(',',m.lcDimVar,3)-At(',',m.lcDimVar,2)-1))
              .Height = Val(Substr(m.lcDimVar,At(',',m.lcDimVar,3)+1,;
                AT(',',m.lcDimVar,4)-At(',',m.lcDimVar,3)-1))
              If At(',',m.lcDimVar,5) > 0
                This.nStickyMode = Int(Val(Substr(m.lcDimVar,At(',',m.lcDimVar,4)+1,;
                  AT(',',m.lcDimVar,5)-At(',',m.lcDimVar,5)-1)))

                This.cOriginalFlags = Allt(Substr(m.lcDimVar,At(',',m.lcDimVar,5)+1,;
                  LEN(m.lcDimVar)))

                If At(This.cSeparator, Thisform.&lcSeparatorData) > 0
                  *!* Separator exist and maybe other user data
                  Thisform.&lcSeparatorData = ;
                    STUFFC(Thisform.&lcSeparatorData, ;
                    AT(This.cSeparator, Thisform.&lcSeparatorData), ;
                    LEN(Thisform.&lcSeparatorData), This.cSeparator + ;
                    This.cOriginalFlags)
                Else
                  Thisform.&lcSeparatorData = ;
                    This.cSeparator + This.cOriginalFlags
                Endif

              Else
                This.nStickyMode = Int(Val(Alltrim(Substr(m.lcDimVar,At(',',m.lcDimVar,4)+1,;
                  LEN(m.lcDimVar)))))
                *!* Do not empty Thisform.&lcSeparatorData
                *!* there coud be some user data
                * Thisform.&lcSeparatorData = ""
              Endif

            Endif
          Endif
        Else
          *!* ATResizer.DBF
          If File(This.cMySystemDir+This.cDimensionFileName+'.DBF')
            Local ;
              lnSelect, ;
              lcSeparatorData

            m.lnSelect = Select()
            m.lcSeparatorData = This.cSeparatorProperty

            If !Used(This.cDimensionFileName)
              Select 0
              Use (This.cMySystemDir+This.cDimensionFileName)
            Else
              Select (This.cDimensionFileName)
            Endif
            Locate For FormName = Left(This.cFormMemPreFix+.Name,60)
            If Found()
              m.llDimSaved = .T.
              .Left = Val(Left(FormDim,At(',',FormDim)-1))
              .Top = Val(Substr(FormDim,At(',',FormDim,1)+1,;
                AT(',',FormDim,2)-At(',',FormDim,1)-1))
              .Width = Val(Substr(FormDim,At(',',FormDim,2)+1,;
                AT(',',FormDim,3)-At(',',FormDim,2)-1))
              .Height = Val(Substr(FormDim,At(',',FormDim,3)+1,;
                AT(',',FormDim,4)-At(',',FormDim,3)-1))
              If At(',',FormDim,5) > 0
                This.nStickyMode = Int(Val(Substr(FormDim,At(',',FormDim,4)+1,;
                  AT(',',FormDim,5)-At(',',FormDim,5)-1)))

                This.cOriginalFlags = Allt(Substr(FormDim,At(',',FormDim,5)+1,;
                  LEN(FormDim)))

                If At(This.cSeparator, Thisform.&lcSeparatorData) > 0
                  *!* Separator exist and maybe other user data
                  Thisform.&lcSeparatorData = ;
                    STUFFC(Thisform.&lcSeparatorData, ;
                    AT(This.cSeparator, Thisform.&lcSeparatorData), ;
                    LEN(Thisform.&lcSeparatorData), This.cSeparator + ;
                    This.cOriginalFlags)
                Else
                  Thisform.&lcSeparatorData = ;
                    This.cSeparator + This.cOriginalFlags
                Endif
              Else
                This.nStickyMode = Int(Val(Alltrim(Substr(FormDim,At(',',FormDim,4)+1,;
                  LEN(FormDim)))))
                *!* Do not empty Thisform.&lcSeparatorData
                *!* there coud be some user data
                * Thisform.&lcSeparatorData = ""
              Endif

              Use In (This.cDimensionFileName)
              Select (m.lnSelect)
            Endif
          Endif
        Endif
      Endif

      *!* Read &cSeparatorProperty and restore
      *!* resize parameter values (Isometric, FontSize etc.)

      If Empty(This.cOriginalFlags)
        *!* iF NOT EMPTY, RESTORED FROM .mem OR .dbf
        This.cOriginalFlags = This.GetFlags(This)
      Endif

      *!* Get Sticky flags
      If This.nStickyMode < 1
        *!* Not used -> use defaults
        This.lStickLeft = .T.
        This.lStickTop = .T.
        This.lStickRight = .T.
        This.lStickBottom = .T.
      Else
        This.lStickLeft = (Subst(This.cOriginalFlags,1,1) == 'T')
        This.lStickTop = (Subst(This.cOriginalFlags,2,1) == 'T')
        This.lStickRight = (Subst(This.cOriginalFlags,3,1) == 'T')
        This.lStickBottom = (Subst(This.cOriginalFlags,4,1) == 'T')
      Endif

      This.lResizeFontSize = (Subst(This.cOriginalFlags,5,1) == 'T')
      This.nMinFontSize = Val(Subst(This.cOriginalFlags,6,2))
      This.lResizeMargin = (Subst(This.cOriginalFlags,8,1) == 'T')
      This.lResizeLineBorderWidth = (Subst(This.cOriginalFlags,9,1) == 'T')
      This.lResizeShapeBorderWidth = (Subst(This.cOriginalFlags,10,1) == 'T')
      This.lResizeDrawWidth = (Subst(This.cOriginalFlags,11,1) == 'T')
      This.lResizeGridLineWidth = (Subst(This.cOriginalFlags,12,1) == 'T')
      This.lResizeDynamicFontSize = (Subst(This.cOriginalFlags,13,1) == 'T')
      This.nMinDynamicFontSize = Val(Subst(This.cOriginalFlags,14,2))
      This.lResizeGridHeaderHeight = (Subst(This.cOriginalFlags,16,1) == 'T')
      This.lResizeGridColumnWidth = (Subst(This.cOriginalFlags,17,1) == 'T')
      This.lResizeGridRowHeight = (Subst(This.cOriginalFlags,18,1) == 'T')
      This.lResizeGridHighlightRowLineWidth = (Subst(This.cOriginalFlags,19,1) == 'T')

      *!* If dimension restored adjust form with new dimensions
      If m.llDimSaved = .T.
        *!* Don't use isometric now. Otherwise
        *!* form is first adjusted with restored dimensions and
        *!* but fixed with isometric values.
        *!* Rather we use here saved dimensions
        m.llIsometric = This.lIsometric
        This.lIsometric = .F.
        This.Resize()
        This.lIsometric = m.llIsometric
        *!* Get correct values for form restored dimensions
        This.nRestoredFormWidth = Int(.Width)      && This.Parent i.e form Width after restoring form dimensions
        This.nRestoredFormHeight = Int(.Height)    && This.Parent i.e form Height after restoring form dimensions
      Endif

    Endwith

  Endproc

  Protected Procedure Error
    Lparameter nError, cMethod, nLine
    Messagebox('Atresizer has an error please'+Chr(13)+;
      'report it to at@mp.utu.net'+Chr(13)+Chr(13)+;
      'Error: '+Allt(Str(m.nError))+Chr(13)+ ;
      'Message: '+Allt(Message())+Chr(13)+ ;
      'Method: '+Allt(m.cMethod)+Chr(13)+ ;
      'Line: '+Allt(Str(m.nLine))+Chr(13)+ ;
      'Source: '+Allt(Message(1)),16,'Resizer error')
    This.lhaderror = .T.
    Return
  Endproc

  Protected Procedure Destroy

    If This.lSaveFormDimensions
      *!* Save dimensions
      *!* This.nStickyMode is also saved
      *!* because when the form is next time
      *!* opened This.nStickyMode value is needed
      *!* to redimension sticky controls correctly.

      *!* Flags to save

      Local ;
        lcFlags

      m.lcFlags = Iif(This.lStickLeft,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lStickTop,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lStickRight,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lStickBottom,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeFontSize,'T','F')
      m.lcFlags = m.lcFlags + Padl(Int(This.nMinFontSize),2,'0')
      m.lcFlags = m.lcFlags + Iif(This.lResizeMargin,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeLineBorderWidth,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeShapeBorderWidth,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeDrawWidth,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeGridLineWidth,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeDynamicFontSize,'T','F')
      m.lcFlags = m.lcFlags + Padl(Int(This.nMinDynamicFontSize),2,'0')
      m.lcFlags = m.lcFlags + Iif(This.lResizeGridHeaderHeight,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeGridColumnWidth,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeGridRowHeight,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeGridHighlightRowLineWidth,'T','F')

      If This.nSaveTo = 0
        *!* ATResizer.MEM
        Local ;
          lcSafety, ;
          lcMemVar, ;
          lcTmpMemVar

        m.lcSafety = Set('Safety')
        Set Safety Off
        m.lcMemVar = This.cFormMemPreFix+Thisform.Name

        &lcMemVar = Allt(Str(Thisform.Left))+','+;
          Allt(Str(Thisform.Top))+','+;
          Allt(Str(Thisform.Width))+','+;
          Allt(Str(Thisform.Height))+','+;
          Allt(Str(This.nStickyMode))+','+;
          m.lcFlags

        * Thisform.&lcSeparatorData

        If File(This.cMySystemDir+This.cDimensionFileName+'.mem')
          *!* Restore all This.cFormMemPreFix)+'*' variables
          *!* this is a workaround for SAVE TO ADDITIVE
          m.lcTmpMemVar = &lcMemVar
          Restore From (This.cMySystemDir+This.cDimensionFileName+'.mem') Additive
          &lcMemVar = m.lcTmpMemVar
        Endif

        Save All Like (This.cFormMemPreFix)+'*' To (This.cMySystemDir+This.cDimensionFileName+'.mem')

        Set Safety &lcSafety

      Else

        *!* ATResizer.DBF
        Local ;
          lnSelect, ;
          lcSeparatorData

        m.lnSelect = Select()

        If !File(This.cMySystemDir+This.cDimensionFileName+'.DBF')
          Create Table (This.cMySystemDir+This.cDimensionFileName) Free ;
            (FormName c(60), ;
            FormDim c(254))
        Else
          If !Used(This.cDimensionFileName)
            Select 0
            Use (This.cMySystemDir+This.cDimensionFileName)
          Else
            Select (This.cDimensionFileName)
          Endif
        Endif

        Locate For FormName = Left(This.cFormMemPreFix+Thisform.Name,60)
        If Found()
          Replace FormDim With Allt(Str(Thisform.Left))+','+;
            Allt(Str(Thisform.Top))+','+;
            Allt(Str(Thisform.Width))+','+;
            Allt(Str(Thisform.Height))+','+;
            Allt(Str(This.nStickyMode))+','+;
            m.lcFlags In (This.cDimensionFileName)
        Else
          Insert Into (This.cDimensionFileName) ;
            (FormName, FormDim) ;
            VALUES (Left(This.cFormMemPreFix+Thisform.Name,60), ;
            Allt(Str(Thisform.Left))+','+;
            Allt(Str(Thisform.Top))+','+;
            Allt(Str(Thisform.Width))+','+;
            Allt(Str(Thisform.Height))+','+;
            Allt(Str(This.nStickyMode))+','+;
            m.lcFlags)
        Endif
        Use In (This.cDimensionFileName)
        Select (m.lnSelect)
      Endif
    Endif
    DoDefault()
  Endproc

  Function Resize(lnXPerCent, lnYPerCent)
    *!* Adjust controls

    If This.lProcessing
      *!* Return if Thisform.Width or Height is changed inside of this class
      Return
    Endif

    *!* Next messagebox is moved to the error procedure
    * IF This.lhaderror
    *   MESSAGEBOX('Atresizer has an error please'+CHR(13)+;
    *              'report to at@mp.utu.net')
    * Endif

    This.lResizePerCent = .F.

    If PCOUNT() > 0
      Do Case
        Case Type('m.lnXPerCent') # 'N' And ;
            TYPE('m.lnYPerCent') # 'N'
          *!* No resizing
          Do Case
            Case This.nShowInfo = 1
              Wait 'No resize done.' Window At Srow()/2,Scol()/2 Nowait
            Case This.nShowInfo = 2
              Messagebox('No resize done.',64,'Resizer info')
          Endcase
          Return .F.
        Case Type('m.lnXPerCent') # 'N'
          This.nXPerCent = Abs(m.lnYPerCent)/100
          This.nYPerCent = Abs(m.lnYPerCent)/100
        Case Type('m.lnYPerCent') # 'N'
          This.nXPerCent = Abs(m.lnXPerCent)/100
          This.nYPerCent = Abs(m.lnXPerCent)/100
        Otherwise
          This.nXPerCent = Abs(m.lnXPerCent)/100
          *!* Next is used only if lIsomteric = .F.
          This.nYPerCent = Abs(m.lnYPerCent)/100

          If This.lIsometric
            If This.nXPerCent >= 1 Or ;
                This.nYPerCent >= 1

              *!* Both value gets the highest one

              This.nXPerCent = Max(This.nXPerCent,This.nYPerCent)
              This.nYPerCent = Max(This.nXPerCent,This.nYPerCent)
            Else

              *!* Both value gets the lowest one

              This.nXPerCent = Min(This.nXPerCent,This.nYPerCent)
              This.nYPerCent = Min(This.nXPerCent,This.nYPerCent)
            Endif
          Endif

      Endcase

      This.lResizePerCent = .T.

      If This.nXPerCent = 1 And This.nYPerCent = 1
        This.lResizePerCent = .F.
        Do Case
          Case This.nPerCentageMode = 1 ;
              AND (Thisform.Width # This.nOriginalFormWidth ;
              OR Thisform.Height # This.nOriginalFormHeight)

            *!* Now we want to resize 100 % from original
            *!* form size (i.e. reset to default).
            *!* Check if current width or height
            *!* differes from original

            This.nReseting = 1 && Reset to original

          Case This.nPerCentageMode = 2 ;
              AND (Thisform.Width # This.nRestoredFormWidth ;
              OR Thisform.Height # This.nRestoredFormHeight)

            *!* Now we want to resize 100 % from restored
            *!* form size (i.e. reset to restored).
            *!* Check if current width or height
            *!* differes from restored

            This.nReseting = 2 && Reset to restored

          Otherwise
            *!* Resize to same size -> no resizing
            Do Case
              Case This.nShowInfo = 1
                Wait 'No resize done.' Window At Srow()/2,Scol()/2 Nowait
              Case This.nShowInfo = 2
                Messagebox('No resize done.',64,'Resizer info')
            Endcase
            Return .F.
        Endcase
      Else
        This.lResizePerCent = .T.
      Endif

    Endif

    Local ;
      lcShowInfo, ;
      loControl

    *!* Make sure that This.nMinFontSize value is more or equal than 4
    If This.nMinFontSize < 4
      This.nMinFontSize = 4
    Endif

    *!* Make sure that This.nMinDynamicFontSize value is more or equal than 4
    If This.nMinDynamicFontSize < 4
      This.nMinDynamicFontSize = 4
    Endif

    *!* Make sure that This.nDenominator value is 1, 2, 3 or 4
    If This.nDenominator < 1
      This.nDenominator = 1
    Endif
    If This.nDenominator > 4
      This.nDenominator = 4
    Endif

    If This.nPerCentageMode # 2 And ;
        This.nPerCentageMode # 3
      *!* Make sure that This.nPerCentageMode value is 1, 2, or 3
      This.nPerCentageMode = 1
    Endif

    *!* Save form before Width and Height now for the
    *!* Next time when coming to resize
    *!* These values is used with Right and Bottom sticky
    This.nFormWidthBeforeResize = This.nResizedWidth
    This.nFormHeightBeforeResize = This.nResizedHeight

    Thisform.MinWidth = Int(This.nOriginalFormWidth/This.nDenominator)
    Thisform.MinHeight = Int(This.nOriginalFormHeight/This.nDenominator)

    Thisform.LockScreen = .T.

    For Each m.loControl In Thisform.Controls
      This.ResizeControls(loControl)
    Endfor

    *!* Show or remove Resize logo on the right bottom corner
    If This.nShowResizeLogo > 0
      If Empty(This.cResizeLogoName)
        This.ShowResizeLogo(.T.)
      Endif
    Else
      If !Empty(This.cResizeLogoName)
        This.ShowResizeLogo(.F.)
      Endif
    Endif

    Thisform.LockScreen = .F.

    If This.nShowInfo > 0
      Local ;
        lnOW, ;
        lnOH

      m.lnOW = This.nFormWidthBeforeResize
      m.lnOH = This.nFormHeightBeforeResize

      m.lcShowInfo = ;
        'Old Width='+Allt(Str(m.lnOW))+Chr(13)+ ;
        'Old Height='+Allt(Str(m.lnOH))+Chr(13)+ ;
        'New Width='+Allt(Str(Thisform.Width))+Chr(13)+ ;
        'New Height='+Allt(Str(Thisform.Height))+Chr(13)+ ;
        'From curr.X='+Allt(Str(100*Thisform.Width/m.lnOW))+'%'+Chr(13)+ ;
        'From curr.Y='+Allt(Str(100*Iif(This.lIsometric, ;
        Thisform.Width/m.lnOW, ;
        Thisform.Height/m.lnOH)))+'%'+Chr(13)+ ;
        ''+Chr(13)+ ;
        'Min Width='+Iif(Thisform.MinWidth < 0, ;
        'Not defined', ;
        allt(Str(Thisform.MinWidth)))+Chr(13)+ ;
        'Min Height='+Iif(Thisform.MinHeight < 0, ;
        'Not defined', ;
        allt(Str(Thisform.MinHeight)))+Chr(13)+ ;
        'Orig. Width='+Allt(Str(This.nOriginalFormWidth))+Chr(13)+ ;
        'Orig. Height='+Allt(Str(This.nOriginalFormHeight))+Chr(13)+ ;
        'Max Width='+Iif(Thisform.MaxWidth < 0, ;
        'Not defined', ;
        allt(Str(Thisform.MaxWidth)))+Chr(13)+ ;
        'Max Height='+Iif(Thisform.MaxHeight < 0, ;
        'Not defined', ;
        allt(Str(Thisform.MaxHeight)))+Chr(13)+ ;
        'From orig.X='+Allt(Str(100*Thisform.Width/This.nOriginalFormWidth))+'%'+Chr(13)+ ;
        'From orig.Y='+Allt(Str(100*Iif(This.lIsometric, ;
        Thisform.Width/This.nOriginalFormWidth, ;
        Thisform.Height/This.nOriginalFormHeight)))+'%'

      If This.nShowInfo = 1
        Wait m.lcShowInfo Window At Srow()/2,Scol()/2 Nowait
      Else
        Messagebox(m.lcShowInfo,64,'Form "'+Allt(Thisform.Caption)+'" dimensions:')
      Endif
    Endif

    *!* Reset Resize flags if any
    This.lProcessing = .F.
    This.nReseting = 0
    This.nXPerCent = 1
    This.nYPerCent = 1

  Endfunc

  Function ResetToDefault
    *!' reseting form back to original size
    Nodefault

    *!* Get Sticky flags
    If This.nStickyMode < 1
      *!* Not used -> use defaults
      This.lStickLeft = .T.
      This.lStickTop = .T.
      This.lStickRight = .T.
      This.lStickBottom = .T.
    Else
      This.lStickLeft = (Subst(This.cOriginalFlags,1,1) == 'T')
      This.lStickTop = (Subst(This.cOriginalFlags,2,1) == 'T')
      This.lStickRight = (Subst(This.cOriginalFlags,3,1) == 'T')
      This.lStickBottom = (Subst(This.cOriginalFlags,4,1) == 'T')
    Endif

    This.lResizeFontSize = (Subst(This.cOriginalFlags,5,1) == 'T')
    This.nMinFontSize = Val(Subst(This.cOriginalFlags,6,2))
    This.lResizeMargin = (Subst(This.cOriginalFlags,8,1) == 'T')
    This.lResizeLineBorderWidth = (Subst(This.cOriginalFlags,9,1) == 'T')
    This.lResizeShapeBorderWidth = (Subst(This.cOriginalFlags,10,1) == 'T')
    This.lResizeDrawWidth = (Subst(This.cOriginalFlags,11,1) == 'T')
    This.lResizeGridLineWidth = (Subst(This.cOriginalFlags,12,1) == 'T')
    This.lResizeDynamicFontSize = (Subst(This.cOriginalFlags,13,1) == 'T')
    This.nMinDynamicFontSize = Val(Subst(This.cOriginalFlags,14,2))
    This.lResizeGridHeaderHeight = (Subst(This.cOriginalFlags,16,1) == 'T')
    This.lResizeGridColumnWidth = (Subst(This.cOriginalFlags,17,1) == 'T')
    This.lResizeGridRowHeight = (Subst(This.cOriginalFlags,18,1) == 'T')
    This.lResizeGridHighlightRowLineWidth = (Subst(This.cOriginalFlags,19,1) == 'T')

    If This.nPerCentageMode = 1
      *!* Reset to original size
      This.nReseting = 1
    Else
      *!* Reset to restored size
      This.nReseting = 2
    Endif
    This.Resize()
  Endfunc

  Function NewX(tnOriginalX)
    If Type('m.tnOriginalX') # 'N'
      Return m.tnOriginalX
    Endif

    Local ;
      lnRetVal

    *!* Changed 07/08/2001
    * m.lnRetVal = m.tnOriginalX*ResizeControls(,,,, 1)  && Width
    *!* Changed back
    m.lnRetVal = m.tnOriginalX*(Thisform.Width/This.nOriginalFormWidth)

    Do Case
      Case This.nShowInfo = 1
        Wait 'Old X = '+Allt(Str(m.tnOriginalX))+Chr(13)+ ;
          'New X = '+Allt(Str(m.lnRetVal))+Chr(13)+ ;
          'X % = '+Allt(Str(100*Thisform.Width/This.nOriginalFormWidth)) ;
          Window At Srow()/2,Scol()/2 Nowait
      Case This.nShowInfo = 2
        Messagebox(;
          'Old X = '+Allt(Str(m.tnOriginalX))+Chr(13)+ ;
          'New X = '+Allt(Str(m.lnRetVal))+Chr(13)+ ;
          'X % = '+Allt(Str(100*Thisform.Width/This.nOriginalFormWidth)) ;
          ,64, 'Resizer info')
    Endcase

    Return m.lnRetVal

  Endfunc

  Function NewY(tnOriginalY)

    If Type('m.tnOriginalY') # 'N'
      Return m.tnOriginalY
    Endif

    Local ;
      lnRetVal

    *!* Changed 07/08/2001
    * m.lnRetVal = m.tnOriginalX*ResizeControls(,,,, 2)
    *!* Changed back
    m.lnRetVal = m.tnOriginalY*(Thisform.Height/This.nOriginalFormHeight)

    Do Case
      Case This.nShowInfo = 1
        Wait 'Old Y = '+Allt(Str(m.tnOriginalY))+Chr(13)+ ;
          'New Y = '+Allt(Str(m.lnRetVal))+Chr(13)+ ;
          'Y % = '+Allt(Str(100*Thisform.Height/This.nOriginalFormHeight)) ;
          Window At Srow()/2,Scol()/2 Nowait
      Case This.nShowInfo = 2
        Messagebox(;
          'Old Y = '+Allt(Str(m.tnOriginalY))+Chr(13)+ ;
          'New Y = '+Allt(Str(m.lnRetVal))+Chr(13)+ ;
          'Y % = '+Allt(Str(100*Thisform.Height/This.nOriginalFormHeight)) ;
          ,64, 'Resizer info')
    Endcase

    Return m.lnRetVal

  Endfunc

  Protected Function lIsometric_Assign(tlNewValue)
    *!* Not used in VFP5 and lower
    *!* This is to prevent MaxButton if Isometric is .T.
    If Type('m.tlNewValue') # 'L'
      Return
    Endif
    If m.tlNewValue = .T.
      Thisform.MaxButton = .F.
    Else
      Thisform.MaxButton = This.lOriginalFormMaxButton
    Endif
    This.lIsometric = m.tlNewValue
  Endfunc

  Function ResizeControls(toControl, toParam1, tnObjType, tcObjName, tnReturnMode)
    *!* Changed to not protected. Now ResizeControls can be used to
    *!* show width- and heightration.
    * Protected Function ResizeControls(toControl, toParam1, tnObjType, tcObjName, tnReturnMode)
    *!* resize controls
    *!* toParam1, toParam2 etc... toParams
    *!* Is used for parameters inside of ResizeControls
    *!* F.ex. look for grid column

    *!* tnObjType is used to define ActiveX Object Type
    *!* 1 = Font
    *!* tcObjName is above object name

    *!* tnReturnMode = 0 Resize
    *!* tnReturnMode = 1 Return Widthratio
    *!* tnReturnMode = 2 Return Heightratio

    If !Type('m.tnObjType') == 'N'
      m.tnObjType = 0
    Endif

    If !Type('m.tnReturnMode') == 'N'
      m.tnReturnMode = 0
    Endif

    Local ;
      lUseArray, ;
      loPage, ;
      loControl, ;
      lnCol, ;
      lnStickyMode, ;
      lnRetVal

    *!* Is Sticky used or not
    m.lnStickyMode = This.nStickyMode

    If !This.lProcessing  && i.e resize called from outside of the resize object

      This.lProcessing = .T.

      If This.nReseting = 0

        If m.lnStickyMode = 2
          *!* Sticky can be changed during the run-time
          This.nBaseFormHeight = Thisform.Height && This.nOriginalFormHeight
          This.nBaseFormWidth = Thisform.Width && This.nOriginalFormWidth
        Else
          If This.lResizePerCent = .T.
            Do Case
              Case This.nPerCentageMode = 1
                *!* From original form size
                This.nBaseFormHeight = This.nOriginalFormHeight
                This.nBaseFormWidth = This.nOriginalFormWidth
              Case This.nPerCentageMode = 2
                *!* From restored form size
                This.nBaseFormHeight = This.nRestoredFormHeight
                This.nBaseFormWidth = This.nRestoredFormWidth
              Case This.nPerCentageMode = 3
                *!* From current form size
                This.nBaseFormHeight = Thisform.Height
                This.nBaseFormWidth = Thisform.Width
            Endcase
          Else
            This.nBaseFormHeight = This.nOriginalFormHeight
            This.nBaseFormWidth = This.nOriginalFormWidth
          Endif
        Endif

        If This.lIsometric

          If This.lResizePerCent = .T.  && Resize by given percentage
            *!* This.nBaseFormWidth used instead of ThisForm.Width
            *!* Only This.nXPerCent is used when This.lIsometric = .T.
            If This.nXPerCent < 1 && We are doing some decreasing
              *!* Be sure that don't decrease more than
              *!' ThisForm.MinWidth and ThisForm.MinHeight
              This.nResizedWidth = Int(Max(Thisform.MinWidth, ;
                This.nXPerCent*This.nBaseFormWidth))
            Else
              *!* Be sure that don't increase more than
              *!' ThisForm.MaxWidth and ThisForm.MaxHeight
              If Thisform.MaxWidth > -1
                This.nResizedWidth = Int(Min(Thisform.MaxWidth, ;
                  This.nXPerCent*This.nBaseFormWidth))
              Else
                *!* No MaxWidth defined
                This.nResizedWidth = Int(This.nXPerCent*This.nBaseFormWidth)
              Endif
            Endif

            This.nResizedHeight = Int(This.nResizedWidth * ;
              (This.nBaseFormHeight/This.nBaseFormWidth))

            *!* This.nResizedWidth and This.nResizedHeight
            *!* has new values for Thisform.Width and Thisform.Height
            *!* Now we have to change This.nBaseFormWidth and
            *!* This.nBaseFormHeight to This.nOriginalFormWidth and
            *!* This.nOriginalFormHeight
            *!* This is done for that WIDTHRATIO and HEIGHTRATIO gets correct value

            This.nBaseFormWidth = This.nOriginalFormWidth
            This.nBaseFormHeight = This.nOriginalFormHeight

          Else && ! lResizePerCent

            *!* We are doing some decreasing
            If Thisform.Width < This.nResizedWidth Or ;
                Thisform.Height < This.nResizedHeight

              Do Case
                Case (Thisform.Width/Thisform.Height) > ;
                    (This.nBaseFormWidth/This.nBaseFormHeight)

                  *!* Y decreased more than X

                  This.nResizedWidth = Int(Thisform.Height * ;
                    (This.nBaseFormWidth/This.nBaseFormHeight))

                  This.nResizedHeight = Int(Thisform.Height)

                Case (Thisform.Width/Thisform.Height) < ;
                    (This.nBaseFormWidth/This.nBaseFormHeight)

                  *!* X decreased more than Y

                  This.nResizedHeight = Int(Thisform.Width * ;
                    (This.nBaseFormHeight/This.nBaseFormWidth))

                  This.nResizedWidth = Int(Thisform.Width)

                Otherwise && Proportional decreasing

                  This.nResizedWidth = Int(Thisform.Width)
                  This.nResizedHeight = Int(Thisform.Height)

              Endcase

            Else && We are doing some increasing

              Do Case
                Case (Thisform.Width/Thisform.Height) < ;
                    (This.nBaseFormWidth/This.nBaseFormHeight)

                  *!* Y increased more than X

                  This.nResizedWidth = Int(Thisform.Height * ;
                    (This.nBaseFormWidth/This.nBaseFormHeight))

                  This.nResizedHeight = Int(Thisform.Height)

                Case (Thisform.Width/Thisform.Height) > ;
                    (This.nBaseFormWidth/This.nBaseFormHeight)

                  *!* X increased more than Y

                  This.nResizedHeight = Int(Thisform.Width * ;
                    (This.nBaseFormHeight/This.nBaseFormWidth))

                  This.nResizedWidth = Int(Thisform.Width)

                Otherwise && Proportional increasing

                  This.nResizedWidth = Int(Thisform.Width)
                  This.nResizedHeight = Int(Thisform.Height)

              Endcase

            Endif  && Decreasing or Increasing

          Endif  && This.lResizePerCent

        Else  && ! lIsomteric

          If This.lResizePerCent = .T.  && Resize by given percentage
            *!* This.nBaseFormWidth used instead of ThisForm.Width
            *!* This.nBaseFormHeight used instead of ThisForm.Height
            *!* Be sure that don't decrease more than
            *!* ThisForm.MinWidth and ThisForm.MinHeight or
            *!* increase more than ThisForm.MaxWidth and
            *!* ThisForm.MaxHeight

            If Thisform.MaxWidth > -1
              This.nResizedWidth = Int(Min(Max(This.nXPerCent*This.nBaseFormWidth, ;
                Thisform.MinWidth), Thisform.MaxWidth))
            Else
              *!* No MaxWidth defined
              This.nResizedWidth = Int(Max(This.nXPerCent*This.nBaseFormWidth, ;
                Thisform.MinWidth))
            Endif

            If Thisform.MaxHeight > -1
              This.nResizedHeight = Int(Min(Max(This.nYPerCent*This.nBaseFormHeight, ;
                Thisform.MinHeight), Thisform.MaxHeight))
            Else
              *!* No MaxHeight defined
              This.nResizedHeight = Int(Max(This.nYPerCent*This.nBaseFormHeight, ;
                Thisform.MinHeight))
            Endif

            *!* This.nResizedWidth and This.nResizedHeight
            *!* has new values for Thisform.Width and Thisform.Height
            *!* Now we have to change This.nBaseFormWidth and
            *!* This.nBaseFormHeight to This.nOriginalFormWidth and
            *!* This.nOriginalFormHeight.
            *!* This is done for that WIDTHRATIO and HEIGHTRATIO gets correct value

            This.nBaseFormWidth = This.nOriginalFormWidth
            This.nBaseFormHeight = This.nOriginalFormHeight

          Else
            This.nResizedWidth = Int(Thisform.Width)
            This.nResizedHeight = Int(Thisform.Height)
          Endif

        Endif  && lIsomteric

      Else
        m.lnStickyMode = 0 && Otherwise can't reset to original sizes
        If This.nReseting = 1
          *!* Reset to original size
          This.nResizedHeight = This.nOriginalFormHeight
          This.nResizedWidth = This.nOriginalFormWidth
          * This.nBaseFormHeight = This.nOriginalFormHeight
          * This.nBaseFormWidth = This.nOriginalFormWidth
        Else && This.nReseting = 2
          *!* Reset to restored size
          This.nResizedHeight = This.nRestoredFormHeight
          This.nResizedWidth = This.nRestoredFormWidth
          * This.nBaseFormHeight = This.nRestoredFormHeight
          * This.nBaseFormWidth = This.nRestoredFormWidth
        Endif
        This.nBaseFormHeight = This.nOriginalFormHeight
        This.nBaseFormWidth = This.nOriginalFormWidth
      Endif

      If This.nReseting > 0 Or This.lIsometric And ;
          (This.nResizedWidth # Thisform.Width Or ;
          This.nResizedHeight # Thisform.Height)

        Thisform.Width = This.nResizedWidth
        Thisform.Height = This.nResizedHeight

      Endif

    Endif

    #Define WIDTHRATIO This.nResizedWidth/This.nBaseFormWidth
    #Define HEIGHTRATIO This.nResizedHeight/This.nBaseFormHeight

    If m.tnReturnMode # 0
      If m.tnReturnMode = 1 && Return Widthratio
        *!* Reset Resize flags if any
        This.lProcessing = .F.
        This.nReseting = 0
        This.nXPerCent = 1
        This.nYPerCent = 1

        Return WIDTHRATIO
      Endif
      If m.tnReturnMode = 2 && Return Heightratio
        *!* Reset Resize flags if any
        This.lProcessing = .F.
        This.nReseting = 0
        This.nXPerCent = 1
        This.nYPerCent = 1

        Return HEIGHTRATIO
      Endif
    Endif

    If Type('m.toControl.BaseClass') == 'C' And ;
        UPPER(m.toControl.BaseClass) = 'LABEL' And ;
        LEFT(m.toControl.Name,Len(m.toControl.Name)-1) == ;
        This.cResizeLogoName

      *!* RESIZE resizer logo (down right corner)

      Local ;
        cLogoName1, ;
        cLogoName2

      m.cLogoName1 = This.cResizeLogoName+'1'
      m.cLogoName2 = This.cResizeLogoName+'2'

      Thisform.&cLogoName1..Left = (Thisform.Width - Fontmetric(7,'Marlett',12)-1)
      Thisform.&cLogoName2..Left = (Thisform.Width - Fontmetric(7,'Marlett',12)-1)
      Thisform.&cLogoName1..Top = (Thisform.Height - Fontmetric(1,'Marlett',12)-1)
      Thisform.&cLogoName2..Top = (Thisform.Height - Fontmetric(1,'Marlett',12)-1)

      Return

    Endif

    If !PEMSTATUS(m.toControl, 'AddProperty', 5) Or This.lVFP5
      m.lUseArray = .T.
    Endif

    *!* VFP3 and VFP5 cannot dig the object name from ActiveX with
    *!* Sys(1272, m.toControl) so we need to pass the object name as a parameter
    If !Type('m.tcObjName') == 'C' Or !m.lUseArray
      m.tcObjName = ''
    Endif

    *!* First we get all control specifid flags from
    *!* user defined (run time changable) variable
    Local ;
      lcFlags, ;
      llStickLeft, ;
      llStickTop, ;
      llStickRight, ;
      llStickBottom, ;
      llResizeFontSize, ;
      lnMinFontSize, ;
      llResizeLineBorderWidth, ;
      llResizeShapeBorderWidth, ;
      llResizeDrawWidth, ;
      llResizeGridLineWidth, ;
      llResizeDynamicFontSize, ;
      lnMinDynamicFontSize, ;
      llResizeGridHeaderHeight, ;
      llResizeGridColumnWidth, ;
      llResizeGridRowHeight, ;
      llResizeGridHighlightRowLineWidth, ;
      llResizeMargin, ;
      lcSys1272Fix, ;
      lnHEIGHTRATIO, ;
      lnWIDTHRATIO

    m.lnWIDTHRATIO = WIDTHRATIO
    m.lnHEIGHTRATIO = HEIGHTRATIO

    m.lcFlags = This.GetFlags(m.toControl)

    m.llResizeFontSize = (Subst(m.lcFlags,5,1) == 'T')
    m.lnMinFontSize = Val(Subst(m.lcFlags,6,2))
    m.llResizeMargin = (Subst(m.lcFlags,8,1) == 'T')
    m.llResizeLineBorderWidth = (Subst(m.lcFlags,9,1) == 'T')
    m.llResizeShapeBorderWidth = (Subst(m.lcFlags,10,1) == 'T')
    m.llResizeDrawWidth = (Subst(m.lcFlags,11,1) == 'T')
    m.llResizeGridLineWidth = (Subst(m.lcFlags,12,1) == 'T')
    m.llResizeDynamicFontSize = (Subst(m.lcFlags,13,1) == 'T')
    m.lnMinDynamicFontSize = Val(Subst(m.lcFlags,14,2))
    m.llResizeGridHeaderHeight = (Subst(m.lcFlags,16,1) == 'T')
    m.llResizeGridColumnWidth = (Subst(m.lcFlags,17,1) == 'T')
    m.llResizeGridRowHeight = (Subst(m.lcFlags,18,1) == 'T')
    m.llResizeGridHighlightRowLineWidth = (Subst(m.lcFlags,19,1) == 'T')

    *!* Get Sticky flags
    Do Case
      Case m.lnStickyMode < 1
        *!* Not used -> use defaults
        m.llStickLeft = .T.
        m.llStickTop = .T.
        m.llStickRight = .T.
        m.llStickBottom = .T.
      Case m.lnStickyMode = 1
        *!* Sticky is Read-only, get from memory
        If m.lUseArray
          m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
          m.lcFlags = This.aDimensions(Ascan(This.aDimensions, ;
            m.lcSys1272Fix+m.tcObjName+'*'+'cOriginalFlags')+1)
        Else
          m.lcFlags = m.toControl.cOriginalFlags
        Endif
        *!* But flags cannot save to some ActiveX objects
        *!* In that case m.lcFlags = .F. that must be chaged
        *!* to character string
        If !Type('m.lcFlags') == 'C'
          m.lcFlags = ''
          m.llStickLeft = .T.
          m.llStickTop = .T.
          m.llStickRight = .T.
          m.llStickBottom = .T.
        Else
          m.llStickLeft = (Subst(m.lcFlags,1,1) == 'T')
          m.llStickTop = (Subst(m.lcFlags,2,1) == 'T')
          m.llStickRight = (Subst(m.lcFlags,3,1) == 'T')
          m.llStickBottom = (Subst(m.lcFlags,4,1) == 'T')
        Endif

      Otherwise
        If !Type('m.lcFlags') == 'C'
          m.lcFlags = ''
          m.llStickLeft = .T.
          m.llStickTop = .T.
          m.llStickRight = .T.
          m.llStickBottom = .T.
        Else
          m.llStickLeft = (Subst(m.lcFlags,1,1) == 'T')
          m.llStickTop = (Subst(m.lcFlags,2,1) == 'T')
          m.llStickRight = (Subst(m.lcFlags,3,1) == 'T')
          m.llStickBottom = (Subst(m.lcFlags,4,1) == 'T')
        Endif
    Endcase

    *!* Flags restored
    *!*
    *!* Now to the resizing business
    *!*
    *!* Case of container look all controls in container
    *!* otherwise Pageframe / Tab fontsize causes problems

    Do Case
      Case Type('m.toControl.BaseClass') == 'C' And ;
          UPPER(m.toControl.BaseClass) = 'PAGEFRAME'

        For Each m.loPage In m.toControl.Pages
          This.ResizeControls(loPage)
        Endfor

      Case Type('m.toControl.BaseClass') == 'C' And ;
          INLIST(Upper(m.toControl.BaseClass), 'PAGE', 'CONTAINER', 'COLUMN')

        For Each m.loControl In m.toControl.Controls
          If Upper(m.loControl.BaseClass) ==  'COLUMN'
            *!* Resize ColumnWidth  m.toParam1 is used for this
            This.ResizeControls(m.loControl, m.toParam1)
          Else
            This.ResizeControls(m.loControl)
          Endif
        Endfor

      Case Type('m.toControl.BaseClass') == 'C' And ;
          UPPER(m.toControl.BaseClass) = 'GRID'
        For m.lnCol = 1 To m.toControl.ColumnCount
          This.ResizeControls(m.toControl.Columns(lnCol), m.llResizeGridColumnWidth)
        Endfor

      Case Type('m.toControl.BaseClass') == 'C' And ;
          INLIST(Upper(Alltrim(m.toControl.BaseClass)), 'COMMANDGROUP', 'OPTIONGROUP')
        Local ;
          lnButton, ;
          llAutoSize

        *!* Autosize doesn't behave well
        *!* Set it first to .F.
        m.llAutoSize = m.toControl.AutoSize
        If m.llAutoSize
          m.toControl.AutoSize = .F.
        Endif

        For lnButton = 1 To m.toControl.ButtonCount
          This.ResizeControls(m.toControl.Buttons(lnButton))
        Endfor

        If m.llAutoSize
          m.toControl.AutoSize = .T.
        Endif

      Case Type('m.toControl.BaseClass') == 'C' And ;
          INLIST(Upper(m.toControl.BaseClass), 'COMBOBOX', 'LISTBOX')

        Local lnCol, lnStart, lnEnd, lnLen, lcColumnWidths
        With m.toControl
          If .ColumnCount < 2
            .ColumnWidths = Alltrim(Str(.Width))
          Else
            lcColumnWidths = ''
            lnStart = 1
            If m.lUseArray
              m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
              For lnCol = 1 To .ColumnCount - 1
                lnEnd = At(',', This.aDimensions(Ascan(This.aDimensions,;
                  m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalColumnWidths')+1), lnCol)
                lnLen = lnEnd - lnStart
                lcColumnWidths = lcColumnWidths + ;
                  IIF(Empty(lcColumnWidths), '', ',') + ;
                  ALLTRIM(Str(Val (Substr(This.aDimensions(Ascan(This.aDimensions,;
                  m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalColumnWidths')+1), lnStart, lnLen)) * ;
                  WIDTHRATIO))
                lnStart = lnEnd + 1
              Endfor
              lnLen = Len(This.aDimensions(Ascan(This.aDimensions,;
                m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalColumnWidths')+1)) - lnStart + 1
              lcColumnWidths = lcColumnWidths + ',' + ;
                ALLTRIM(Str(Val(Substr(This.aDimensions(Ascan(This.aDimensions,;
                m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalColumnWidths')+1), lnStart, lnLen)) * ;
                WIDTHRATIO))
              .ColumnWidths = lcColumnWidths
            Else
              For lnCol = 1 To .ColumnCount - 1
                lnEnd = At(',', .nOriginalColumnWidths, lnCol)
                lnLen = lnEnd - lnStart
                lcColumnWidths = lcColumnWidths + ;
                  IIF(Empty(lcColumnWidths), '', ',') + ;
                  ALLTRIM(Str(Val(Substr(.nOriginalColumnWidths, lnStart, lnLen)) * ;
                  WIDTHRATIO))
                lnStart = lnEnd + 1
              Endfor
              lnLen = Len(.nOriginalColumnWidths) - lnStart + 1
              lcColumnWidths = lcColumnWidths + ',' + ;
                ALLTRIM(Str(Val(Substr(.nOriginalColumnWidths, lnStart, lnLen)) * ;
                WIDTHRATIO))
              .ColumnWidths = lcColumnWidths
            Endif
          Endif
        Endwith

      Case Type('m.toControl.BaseClass') == 'C' And ;
          UPPER(m.toControl.BaseClass) = 'OLECONTROL'
        *!* If tehere are any Control collections
        *!* Usually none
        If !Type('m.toControl.Controls') == 'U' And !Isnull(m.toControl.Controls)
          For Each m.loControl In m.toControl.Controls
            This.ResizeControls(m.loControl)
          Endfor
        Endif

        *!* VFP3 and VFP5 cannot dig the object name from ActiveX with
        *!* Sys(1272, m.toControl) so wee need to pass the object name as a parameter
        *!* Object dimensions
        If Type('m.toControl.Object') == 'O' And !Isnull(m.toControl.Object)
          *!* MS OUTLINE, TreeView, ListView, FlexGrid, DBGrid
          *!* ,,1 1 = Resizing FontSize
          If !Type('m.toControl.Object.Font.Size') == 'U' And !Isnull(m.toControl.Object.Font.Size)
            This.ResizeControls(m.toControl.Object.Font,,1,This.Sys1272Fix(m.toControl)+'.Object.Font')
          Endif

          *!* MS CALENDAR
          If !Type('m.toControl.Object.Dayfont.Size') == 'U' And !Isnull(m.toControl.Object.Dayfont.Size)
            This.ResizeControls(m.toControl.Object.Dayfont,,1,This.Sys1272Fix(m.toControl)+'.Object.Dayfont')
          Endif
          If !Type('m.toControl.Object.Gridfont.Size') == 'U' And !Isnull(m.toControl.Object.Gridfont.Size)
            This.ResizeControls(m.toControl.Object.Gridfont,,1,This.Sys1272Fix(m.toControl)+'.Object.Gridfont')
          Endif
          If !Type('m.toControl.Object.Titlefont.Size') == 'U' And !Isnull(m.toControl.Object.Titlefont.Size)
            This.ResizeControls(m.toControl.Object.Titlefont,,1,This.Sys1272Fix(m.toControl)+'.Object.Titlefont')
          Endif

          *!* Add other Activex's font sizes and other dimensions here
          *!* But please send me an e-mail what added so that I can upgrade this tool
          *!* to others.

        Endif

      Otherwise
        *!* This is for the future and message purpose
        *!*
    Endcase

    *!* Column width is not handled here
    If Type('m.toControl.BaseClass') == 'C' And ;
        m.toControl.BaseClass # "Column" And ;
        m.toControl.Parent.BaseClass # "Grid"

      *!* Before we can resize object check
      *!* If there is a 'Sticky'
      If m.lnStickyMode = 0
        *!* No Sticky

        *!* If there is a move method Use it
        If PEMSTATUS(m.toControl, 'Width', 5) And ;
            PEMSTATUS(m.toControl, 'Height', 5) And ;
            PEMSTATUS(m.toControl, 'Top', 5) And ;
            PEMSTATUS(m.toControl, 'Left', 5) And ;
            PEMSTATUS(m.toControl, 'Move', 5) And ;
            UPPER(PEMSTATUS(m.toControl, 'Move', 3)) == 'METHOD'

          Local ;
            lnMoveLeft, ;
            lnMoveTop, ;
            lnMoveWidth, ;
            lnMoveHeight

          If m.lUseArray
            m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

            m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions,;
              m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
            m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
              m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
            m.lnMoveWidth = This.aDimensions(Ascan(This.aDimensions,;
              m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1)*WIDTHRATIO
            m.lnMoveHeight = This.aDimensions(Ascan(This.aDimensions,;
              m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight')+1)*HEIGHTRATIO

          Else
            m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
            m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
            m.lnMoveWidth = m.toControl.nOriginalWidth * WIDTHRATIO
            m.lnMoveHeight = m.toControl.nOriginalHeight * HEIGHTRATIO
          Endif

          m.toControl.Move(m.lnMoveLeft, m.lnMoveTop, m.lnMoveWidth, m.lnMoveHeight)

        Else

          If PEMSTATUS(m.toControl, 'Width', 5)
            If m.lUseArray
              m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

              m.toControl.Width = This.aDimensions(Ascan(This.aDimensions,;
                m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1)*WIDTHRATIO
            Else
              m.toControl.Width = m.toControl.nOriginalWidth * WIDTHRATIO
            Endif
          Endif

          If PEMSTATUS(m.toControl, 'Height', 5)
            If m.lUseArray
              m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

              m.toControl.Height = This.aDimensions(Ascan(This.aDimensions,;
                m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight')+1)*HEIGHTRATIO
            Else
              m.toControl.Height = m.toControl.nOriginalHeight * HEIGHTRATIO
            Endif
          Endif

          If PEMSTATUS(m.toControl, 'Top', 5)
            If m.lUseArray
              m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

              m.toControl.Top = This.aDimensions(Ascan(This.aDimensions,;
                m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
            Else
              m.toControl.Top = m.toControl.nOriginalTop * HEIGHTRATIO
            Endif
          Endif

          If PEMSTATUS(m.toControl, 'Left', 5)
            If m.lUseArray
              m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

              m.toControl.Left = This.aDimensions(Ascan(This.aDimensions, ;
                m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
            Else
              m.toControl.Left = m.toControl.nOriginalLeft * WIDTHRATIO
            Endif
          Endif

        Endif

      Else

        *!* If m.lnStickyMode = 1
        *!* Use Original dimensions to resize
        *!* Else Current dimensions

        * If m.llStickLeft or m.llStickTop or ;
        *     m.llStickRight or m.llStickBottom
        *   SET STEP ON
        * Endif

        *!*  L T R B      Control Dimensions / what is changed)
        *!*  Sticky FLAG  Left      Top      Height     Width
        *!*
        *!*  L T R B       X         X         X          X
        *!*  L T R _       X         X         0          X
        *!*  L T _ B       X         X         X          0
        *!*  L _ R B       X         X         0          X
        *!*  _ T R B       0         X         X          0
        *!*  L _ _ B       X         X         0          0
        *!*  L _ R _       X         0         0          X
        *!*  L T _ _       X         X         0          0
        *!*  _ T R _       X         X         0          0
        *!*  _ T _ B       0         X         X          0
        *!*  _ _ R B       X         X         0          0
        *!*  _ _ _ B       0         X         0          0
        *!*  _ _ R _       X         0         0          0
        *!*  _ T _ _       0         X         0          0
        *!*  L _ _ _       X         0         0          0
        *!*  _ _ _ _       0         0         0          0


        Do Case
          Case m.llStickLeft And m.llStickTop And ;
              m.llStickRight And m.llStickBottom
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  L T R B       X         X         X          X
            If PEMSTATUS(m.toControl, 'Left', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Top * HEIGHTRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveHeight = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight')+1)*HEIGHTRATIO
                Else
                  m.lnMoveHeight = m.toControl.nOriginalHeight * HEIGHTRATIO
                Endif
              Else
                m.lnMoveHeight =  m.toControl.Height * HEIGHTRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveWidth = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1)*WIDTHRATIO
                Else
                  m.lnMoveWidth = m.toControl.nOriginalWidth * WIDTHRATIO
                Endif
              Else
                m.lnMoveWidth = m.toControl.Width * WIDTHRATIO
              Endif
            Endif

          Case m.llStickLeft And m.llStickTop And ;
              m.llStickRight
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  L T R _       X         X         0          X
            If PEMSTATUS(m.toControl, 'Left', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Top * HEIGHTRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              m.lnMoveHeight = m.toControl.Height
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveWidth = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1)*WIDTHRATIO
                Else
                  m.lnMoveWidth = m.toControl.nOriginalWidth * WIDTHRATIO
                Endif
              Else
                m.lnMoveWidth = m.toControl.Width * WIDTHRATIO
              Endif
            Endif

          Case m.llStickLeft And m.llStickTop ;
              AND m.llStickBottom
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  L T _ B       X         X         X          0
            If PEMSTATUS(m.toControl, 'Left', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Top * HEIGHTRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveHeight = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight')+1)*HEIGHTRATIO
                Else
                  m.lnMoveHeight = m.toControl.nOriginalHeight * HEIGHTRATIO
                Endif
              Else
                m.lnMoveHeight =  m.toControl.Height * HEIGHTRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              m.lnMoveWidth = m.toControl.Width
            Endif

          Case m.llStickLeft And ;
              m.llStickRight And m.llStickBottom
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  L _ R B       X         X         X          X
            If PEMSTATUS(m.toControl, 'Left', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5) And ;
                PEMSTATUS(m.toControl, 'Height', 5)
              *!* First we calculate what Top and Height should be
              *!* If Y-dimension of the control would resize
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                  m.lnMoveHeight = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                  m.lnMoveHeight = m.toControl.nOriginalHeight * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Top * HEIGHTRATIO
                m.lnMoveHeight =  m.toControl.Height * HEIGHTRATIO
              Endif
              *!* Based of above calculated value, we calculate
              *!* Correct Top dimension (and Height)
              m.lnMoveTop = m.lnMoveTop + m.lnMoveHeight - m.toControl.Height
              m.lnMoveHeight = m.toControl.Height
            Else
              *!* Odd situation when control has a Left property
              *!* But no Width property, maybe Circle in the future
              *!* Circle Left, Top, Radius ??
              If PEMSTATUS(m.toControl, 'Top', 5)
                m.lnMoveTop =  This.nResizedHeight - ;
                  HEIGHTRATIO * (This.nFormWidthBeforeResize - ;
                  m.toControl.Top)
              Endif
              *!* Next not possible
              If PEMSTATUS(m.toControl, 'Height', 5)
                m.lnMoveHeight = m.toControl.Height
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveWidth = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1)*WIDTHRATIO
                Else
                  m.lnMoveWidth = m.toControl.nOriginalWidth * WIDTHRATIO
                Endif
              Else
                m.lnMoveWidth = m.toControl.Width * WIDTHRATIO
              Endif
            Endif

          Case m.llStickTop And ;
              m.llStickRight And m.llStickBottom
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  _ T R B       0         X         X          0
            If PEMSTATUS(m.toControl, 'Left', 5) And ;
                PEMSTATUS(m.toControl, 'Width', 5)
              *!* First we calculate what Left and Width should be
              *!* If X-dimension of the control would resize
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                  m.lnMoveWidth = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                  m.lnMoveWidth = m.toControl.nOriginalWidth * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
                m.lnMoveWidth =  m.toControl.Width * WIDTHRATIO
              Endif
              *!* Based of above calculated value, we calculate
              *!* Correct left dimension (and Width)
              m.lnMoveLeft =  m.lnMoveLeft + m.lnMoveWidth - m.toControl.Width
              m.lnMoveWidth = m.toControl.Width
            Else
              *!* Odd situation when control has a Left property
              *!* But no Width property, maybe Circle in the future
              *!* Circle Left, Top, Radius ??
              If PEMSTATUS(m.toControl, 'Left', 5)
                m.lnMoveLeft =  This.nResizedWidth - ;
                  WIDTHRATIO * (This.nFormWidthBeforeResize - ;
                  m.toControl.Left)
              Endif
              *!* Next not possible
              If PEMSTATUS(m.toControl, 'Width', 5)
                m.lnMoveWidth = m.toControl.Width
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Top * HEIGHTRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveHeight = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight')+1)*HEIGHTRATIO
                Else
                  m.lnMoveHeight = m.toControl.nOriginalHeight * HEIGHTRATIO
                Endif
              Else
                m.lnMoveHeight =  m.toControl.Height * HEIGHTRATIO
              Endif
            Endif

          Case m.llStickLeft And m.llStickBottom
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  L _ _ B       X         X         0          0
            If PEMSTATUS(m.toControl, 'Left', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5) And ;
                PEMSTATUS(m.toControl, 'Height', 5)
              *!* First we calculate what Top and Height should be
              *!* If Y-dimension of the control would resize
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                  m.lnMoveHeight = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                  m.lnMoveHeight = m.toControl.nOriginalHeight * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Top * HEIGHTRATIO
                m.lnMoveHeight =  m.toControl.Height * HEIGHTRATIO
              Endif
              *!* Based of above calculated value, we calculate
              *!* Correct Top dimension (and Height)
              m.lnMoveTop = m.lnMoveTop + m.lnMoveHeight - m.toControl.Height
              m.lnMoveHeight = m.toControl.Height
            Else
              *!* Odd situation when control has a Left property
              *!* But no Width property, maybe Circle in the future
              *!* Circle Left, Top, Radius ??
              If PEMSTATUS(m.toControl, 'Top', 5)
                m.lnMoveTop =  This.nResizedHeight - ;
                  HEIGHTRATIO * (This.nFormWidthBeforeResize - ;
                  m.toControl.Top)
              Endif
              *!* Next not possible
              If PEMSTATUS(m.toControl, 'Height', 5)
                m.lnMoveHeight = m.toControl.Height
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              m.lnMoveWidth = m.toControl.Width
            Endif

          Case m.llStickLeft And m.llStickRight
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  L _ R _       X         0         0          X
            If PEMSTATUS(m.toControl, 'Left', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5)
              m.lnMoveTop = m.toControl.Top
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              m.lnMoveHeight = m.toControl.Height
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveWidth = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1)*WIDTHRATIO
                Else
                  m.lnMoveWidth = m.toControl.nOriginalWidth * WIDTHRATIO
                Endif
              Else
                m.lnMoveWidth = m.toControl.Width * WIDTHRATIO
              Endif
            Endif

          Case m.llStickLeft And m.llStickTop
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  L T _ _       X         X         0          0
            If PEMSTATUS(m.toControl, 'Left', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Top * HEIGHTRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              m.lnMoveHeight = m.toControl.Height
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              m.lnMoveWidth = m.toControl.Width
            Endif

          Case m.llStickTop And m.llStickRight
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  _ T R _       X         X         0          0
            If PEMSTATUS(m.toControl, 'Left', 5) And ;
                PEMSTATUS(m.toControl, 'Width', 5)
              *!* First we calculate what Left and Width should be
              *!* If X-dimension of the control would resize
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                  m.lnMoveWidth = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                  m.lnMoveWidth = m.toControl.nOriginalWidth * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
                m.lnMoveWidth =  m.toControl.Width * WIDTHRATIO
              Endif
              *!* Based of above calculated value, we calculate
              *!* Correct left dimension (and Width)
              m.lnMoveLeft =  m.lnMoveLeft + m.lnMoveWidth - m.toControl.Width
              m.lnMoveWidth = m.toControl.Width
            Else
              *!* Odd situation when control has a Left property
              *!* But no Width property, maybe Circle in the future
              *!* Circle Left, Top, Radius ??
              If PEMSTATUS(m.toControl, 'Left', 5)
                m.lnMoveLeft =  This.nResizedWidth - ;
                  WIDTHRATIO * (This.nFormWidthBeforeResize - ;
                  m.toControl.Left)
              Endif
              *!* Next not possible
              If PEMSTATUS(m.toControl, 'Width', 5)
                m.lnMoveWidth = m.toControl.Width
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Top * HEIGHTRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              m.lnMoveHeight = m.toControl.Height
            Endif

          Case m.llStickTop And m.llStickBottom
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  _ T _ B       0         X         X          0
            If PEMSTATUS(m.toControl, 'Top', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Width * HEIGHTRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveHeight = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight')+1)*HEIGHTRATIO
                Else
                  m.lnMoveHeight = m.toControl.nOriginalHeight * HEIGHTRATIO
                Endif
              Else
                m.lnMoveHeight =  m.toControl.Height * HEIGHTRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Left', 5)
              m.lnMoveLeft = m.toControl.Left
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              m.lnMoveWidth = m.toControl.Width
            Endif

          Case m.llStickRight And m.llStickBottom
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  _ _ R B       X         X         0          0
            If PEMSTATUS(m.toControl, 'Left', 5) And ;
                PEMSTATUS(m.toControl, 'Width', 5)
              *!* First we calculate what Left and Width should be
              *!* If X-dimension of the control would resize
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                  m.lnMoveWidth = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                  m.lnMoveWidth = m.toControl.nOriginalWidth * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
                m.lnMoveWidth =  m.toControl.Width * WIDTHRATIO
              Endif
              *!* Based of above calculated value, we calculate
              *!* Correct left dimension (and Width)
              m.lnMoveLeft =  m.lnMoveLeft + m.lnMoveWidth - m.toControl.Width
              m.lnMoveWidth = m.toControl.Width
            Else
              *!* Odd situation when control has a Left property
              *!* But no Width property, maybe Circle in the future
              *!* Circle Left, Top, Radius ??
              If PEMSTATUS(m.toControl, 'Left', 5)
                m.lnMoveLeft =  This.nResizedWidth - ;
                  WIDTHRATIO * (This.nFormWidthBeforeResize - ;
                  m.toControl.Left)
              Endif
              *!* Next not possible
              If PEMSTATUS(m.toControl, 'Width', 5)
                m.lnMoveWidth = m.toControl.Width
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5) And ;
                PEMSTATUS(m.toControl, 'Height', 5)
              *!* First we calculate what Top and Height should be
              *!* If Y-dimension of the control would resize
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                  m.lnMoveHeight = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                  m.lnMoveHeight = m.toControl.nOriginalHeight * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Top * HEIGHTRATIO
                m.lnMoveHeight =  m.toControl.Height * HEIGHTRATIO
              Endif
              *!* Based of above calculated value, we calculate
              *!* Correct Top dimension (and Height)
              m.lnMoveTop = m.lnMoveTop + m.lnMoveHeight - m.toControl.Height
              m.lnMoveHeight = m.toControl.Height
            Else
              *!* Odd situation when control has a Left property
              *!* But no Width property, maybe Circle in the future
              *!* Circle Left, Top, Radius ??
              If PEMSTATUS(m.toControl, 'Top', 5)
                m.lnMoveTop =  This.nResizedHeight - ;
                  HEIGHTRATIO * (This.nFormWidthBeforeResize - ;
                  m.toControl.Top)
              Endif
              *!* Next not possible
              If PEMSTATUS(m.toControl, 'Height', 5)
                m.lnMoveHeight = m.toControl.Height
              Endif
            Endif

          Case m.llStickBottom
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  _ _ _ B       0         X         0          0
            If PEMSTATUS(m.toControl, 'Left', 5)
              m.lnMoveLeft = m.toControl.Left
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5) And ;
                PEMSTATUS(m.toControl, 'Height', 5)
              *!* First we calculate what Top and Height should be
              *!* If Y-dimension of the control would resize
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                  m.lnMoveHeight = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                  m.lnMoveHeight = m.toControl.nOriginalHeight * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Top * HEIGHTRATIO
                m.lnMoveHeight =  m.toControl.Height * HEIGHTRATIO
              Endif
              *!* Based of above calculated value, we calculate
              *!* Correct Top dimension (and Height)
              m.lnMoveTop = m.lnMoveTop + m.lnMoveHeight - m.toControl.Height
              m.lnMoveHeight = m.toControl.Height
            Else
              *!* Odd situation when control has a Left property
              *!* But no Width property, maybe Circle in the future
              *!* Circle Left, Top, Radius ??
              If PEMSTATUS(m.toControl, 'Top', 5)
                m.lnMoveTop =  This.nResizedHeight - ;
                  HEIGHTRATIO * (This.nFormWidthBeforeResize - ;
                  m.toControl.Top)
              Endif
              *!* Next not possible
              If PEMSTATUS(m.toControl, 'Height', 5)
                m.lnMoveHeight = m.toControl.Height
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              m.lnMoveWidth = m.toControl.Width
            Endif

          Case m.llStickRight
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  _ _ R _       X         0         0          0
            If PEMSTATUS(m.toControl, 'Left', 5) And ;
                PEMSTATUS(m.toControl, 'Width', 5)
              *!* First we calculate what Left and Width should be
              *!* If X-dimension of the control would resize
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                  m.lnMoveWidth = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                  m.lnMoveWidth = m.toControl.nOriginalWidth * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
                m.lnMoveWidth =  m.toControl.Width * WIDTHRATIO
              Endif
              *!* Based of above calculated value, we calculate
              *!* Correct left dimension (and Width)
              m.lnMoveLeft =  m.lnMoveLeft + m.lnMoveWidth - m.toControl.Width
              m.lnMoveWidth = m.toControl.Width
            Else
              *!* Odd situation when control has a Left property
              *!* But no Width property, maybe Circle in the future
              *!* Circle Left, Top, Radius ??
              If PEMSTATUS(m.toControl, 'Left', 5)
                m.lnMoveLeft =  This.nResizedWidth - ;
                  WIDTHRATIO * (This.nFormWidthBeforeResize - ;
                  m.toControl.Left)
              Endif
              *!* Next not possible
              If PEMSTATUS(m.toControl, 'Width', 5)
                m.lnMoveWidth = m.toControl.Width
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5)
              m.lnMoveTop = m.toControl.Top
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              m.lnMoveHeight = m.toControl.Height
            Endif

          Case m.llStickTop
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  _ T _ _       0         X         0          0
            If PEMSTATUS(m.toControl, 'Left', 5)
              m.lnMoveLeft = m.toControl.Left
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
                  m.lnMoveTop = This.aDimensions(Ascan(This.aDimensions,;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1)*HEIGHTRATIO
                Else
                  m.lnMoveTop = m.toControl.nOriginalTop * HEIGHTRATIO
                Endif
              Else
                m.lnMoveTop =  m.toControl.Top * HEIGHTRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              m.lnMoveHeight = m.toControl.Height
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              m.lnMoveWidth = m.toControl.Width
            Endif

          Case m.llStickLeft
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  L _ _ _       X         0         0          0
            If PEMSTATUS(m.toControl, 'Left', 5)
              If m.lnStickyMode = 1
                If m.lUseArray
                  m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
                  m.lnMoveLeft = This.aDimensions(Ascan(This.aDimensions, ;
                    m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1)*WIDTHRATIO
                Else
                  m.lnMoveLeft = m.toControl.nOriginalLeft * WIDTHRATIO
                Endif
              Else
                m.lnMoveLeft =  m.toControl.Left * WIDTHRATIO
              Endif
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5)
              m.lnMoveTop = m.toControl.Top
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              m.lnMoveHeight = m.toControl.Height
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              m.lnMoveWidth = m.toControl.Width
            Endif


          Otherwise
            *!*  L T R B      Control Dimensions
            *!*  Sticky FLAG  Left      Top      Height     Width
            *!*  _ _ _ _       0         0         0          0

            If PEMSTATUS(m.toControl, 'Left', 5)
              m.lnMoveLeft = m.toControl.Left
            Endif
            If PEMSTATUS(m.toControl, 'Top', 5)
              m.lnMoveTop = m.toControl.Top
            Endif
            If PEMSTATUS(m.toControl, 'Height', 5)
              m.lnMoveHeight = m.toControl.Height
            Endif
            If PEMSTATUS(m.toControl, 'Width', 5)
              m.lnMoveWidth = m.toControl.Width
            Endif

        Endcase

        If PEMSTATUS(m.toControl, 'Width', 5) And ;
            PEMSTATUS(m.toControl, 'Height', 5) And ;
            PEMSTATUS(m.toControl, 'Top', 5) And ;
            PEMSTATUS(m.toControl, 'Left', 5) And ;
            PEMSTATUS(m.toControl, 'Move', 5) And ;
            UPPER(PEMSTATUS(m.toControl, 'Move', 3)) == 'METHOD'

          m.toControl.Move(m.lnMoveLeft, m.lnMoveTop, m.lnMoveWidth, m.lnMoveHeight)

        Else

          If PEMSTATUS(m.toControl, 'Left', 5)
            m.toControl.Left = m.lnMoveLeft
          Endif
          If PEMSTATUS(m.toControl, 'Top', 5)
            m.toControl.Top = m.lnMoveTop
          Endif
          If PEMSTATUS(m.toControl, 'Height', 5)
            m.toControl.Height = m.lnMoveHeight
          Endif
          If PEMSTATUS(m.toControl, 'Width', 5)
            m.toControl.Width = m.lnMoveWidth
          Endif

        Endif

      Endif
    Endif


    *!* Interactive reset to default per property added
    *!* 10/07/2001
    If PEMSTATUS(m.toControl, 'Fontsize', 5)
      If m.llResizeFontSize
        m.lnWIDTHRATIO = WIDTHRATIO
        m.lnHEIGHTRATIO = HEIGHTRATIO
      Else
        m.lnWIDTHRATIO = 1
        m.lnHEIGHTRATIO = 1
      Endif
      *!* Somehow grid fontsize resizes column width too.
      *!* Save original Column widths to restore after Fontsize
      If Type('m.toControl.BaseClass') == 'C' And ;
          m.toControl.BaseClass = 'Grid' And ;
          m.llResizeGridColumnWidth = .F.
        Local ;
          laColumnWidth[1]
        For m.lnCol = 1 To m.toControl.ColumnCount
          Dimension laColumnWidth[m.lnCol]
          m.laColumnWidth[m.lnCol] = toControl.Columns(m.lnCol).Width
        Endfor
      Endif
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        m.toControl.FontSize = Iif(Int(This.aDimensions(Ascan(This.aDimensions, ;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalFontSize')+1)* m.lnHEIGHTRATIO) < ;
          This.nMinFontSize, This.nMinFontSize, ;
          INT(This.aDimensions(Ascan(This.aDimensions, ;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalFontSize')+1)* m.lnHEIGHTRATIO))
      Else
        m.toControl.FontSize = Iif(Int(m.toControl.nOriginalFontSize * m.lnHEIGHTRATIO) < ;
          This.nMinFontSize, This.nMinFontSize, Int(m.toControl.nOriginalFontSize * m.lnHEIGHTRATIO))
      Endif
      *!* Somehow grid fontsize resizes column width too.
      *!* So resize to back if m.llResizeGridColumnWidth = .F.
      If Type('m.toControl.BaseClass') == 'C' And ;
          m.toControl.BaseClass = 'Grid' And ;
          m.llResizeGridColumnWidth = .F.
        For m.lnCol = 1 To m.toControl.ColumnCount
          toControl.Columns(m.lnCol).Width = m.laColumnWidth[m.lnCol]
        Endfor
      Endif
      m.lnWIDTHRATIO = WIDTHRATIO
      m.lnHEIGHTRATIO = HEIGHTRATIO
    Endif

    *!* Next two are ReadOnly -> not used here
    *!* Pageframe
    * If PEMSTATUS(m.toControl, 'PageWidth', 5)
    *   If m.lUseArray
    *    m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
    *     m.toControl.PageWidth = This.aDimensions(Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+;
    *       'nOriginalPageWidth')+1)* m.lnWIDTHRATIO
    *   Else
    *     m.toControl.PageWidth = m.toControl.nOriginalPageWidth * m.lnWIDTHRATIO
    *   Endif
    * Endif

    *!* Pageframe
    * If PEMSTATUS(m.toControl, 'PageHeight', 5)
    *   If m.lUseArray
    *    m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
    *     m.toControl.PageHeight = This.aDimensions(Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+;
    *       'nOriginalPageHeight')+1)* m.lnHEIGHTRATIO
    *   Else
    *     m.toControl. = m.toControl.nOriginalPageHeight * m.lnHEIGHTRATIO
    *   Endif
    * Endif

    *!* Grid
    If PEMSTATUS(m.toControl, 'GridLineWidth', 5)
      If m.llResizeGridLineWidth
        m.lnWIDTHRATIO = WIDTHRATIO
        m.lnHEIGHTRATIO = HEIGHTRATIO
      Else
        m.lnWIDTHRATIO = 1
        m.lnHEIGHTRATIO = 1
      Endif
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        m.toControl.GridLineWidth = Iif(Int(This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalGridLineWidth')+1) * m.lnHEIGHTRATIO) < ;
          1, 1, Iif(Int(This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalGridLineWidth')+1) * m.lnHEIGHTRATIO) > 7, ;
          7, Int(This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalGridLineWidth')+1) * m.lnHEIGHTRATIO)))
      Else
        m.toControl.GridLineWidth = Iif(Int(m.toControl.nOriginalGridLineWidth * m.lnHEIGHTRATIO) < ;
          1, 1, Iif(Int(m.toControl.nOriginalGridLineWidth * m.lnHEIGHTRATIO) > 7, ;
          7, Int(m.toControl.nOriginalGridLineWidth * m.lnHEIGHTRATIO)))
      Endif
      m.lnWIDTHRATIO = WIDTHRATIO
      m.lnHEIGHTRATIO = HEIGHTRATIO
    Endif

    *!* Grid Column Width
    If Type('m.toControl.BaseClass') == 'C' And ;
        m.toControl.BaseClass = "Column" And ;
        m.toControl.Parent.BaseClass = "Grid" And ;
        m.toParam1
      If PEMSTATUS(m.toControl, 'Width', 5)
        If m.lUseArray
          m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
          m.toControl.Width = This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1)* m.lnWIDTHRATIO
        Else
          m.toControl.Width = m.toControl.nOriginalWidth * m.lnWIDTHRATIO
        Endif
      Endif
    Endif

    *!* Grid
    If PEMSTATUS(m.toControl, 'RowHeight', 5)
      If m.llResizeGridRowHeight
        m.lnWIDTHRATIO = WIDTHRATIO
        m.lnHEIGHTRATIO = HEIGHTRATIO
      Else
        m.lnWIDTHRATIO = 1
        m.lnHEIGHTRATIO = 1
      Endif
      *!* Do not decrease below the minimum fontsize
      If m.lUseArray
        If This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalRowHeight')+1) > 0  && If RowHeight is set to ñ1 (Auto),
          *!* it automatically resizes the rows to fit
          *!* the current FontSize property setting.
          m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

          m.toControl.RowHeight = Iif(This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalRowHeight')+1)* m.lnHEIGHTRATIO < ;
            This.nMinFontSize, This.nMinFontSize, This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalRowHeight')+1)* m.lnHEIGHTRATIO)

          * m.toControl.RowHeight = This.aDimensions(Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+;
          *  'nOriginalRowHeight')+1)* m.lnHEIGHTRATIO
        Endif
      Else
        If m.toControl.nOriginalRowHeight > 0
          m.toControl.RowHeight = Iif(m.toControl.nOriginalRowHeight* m.lnHEIGHTRATIO < ;
            This.nMinFontSize, This.nMinFontSize, m.toControl.nOriginalRowHeight* m.lnHEIGHTRATIO)
          * m.toControl.RowHeight = m.toControl.nOriginalRowHeight* m.lnHEIGHTRATIO
        Endif
      Endif
      m.lnWIDTHRATIO = WIDTHRATIO
      m.lnHEIGHTRATIO = HEIGHTRATIO
    Endif

    *!* Grid
    If PEMSTATUS(m.toControl, 'HeaderHeight', 5)
      If m.llResizeGridHeaderHeight
        m.lnWIDTHRATIO = WIDTHRATIO
        m.lnHEIGHTRATIO = HEIGHTRATIO
      Else
        m.lnWIDTHRATIO = 1
        m.lnHEIGHTRATIO = 1
      Endif
      *!* Do not decrease below the minimum fontsize
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        m.toControl.HeaderHeight = Iif(This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeaderHeight')+1)* m.lnHEIGHTRATIO < ;
          This.nMinFontSize, This.nMinFontSize, This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeaderHeight')+1)* m.lnHEIGHTRATIO)
        * m.toControl.HeaderHeight = This.aDimensions(Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+;
        *  'nOriginalHeaderHeight')+1)* m.lnHEIGHTRATIO
      Else
        m.toControl.HeaderHeight = Iif(m.toControl.nOriginalHeaderHeight * m.lnHEIGHTRATIO < ;
          This.nMinFontSize, This.nMinFontSize, m.toControl.nOriginalHeaderHeight* m.lnHEIGHTRATIO)
        * m.toControl.HeaderHeight = m.toControl.nOriginalGridLineWidth*WIDTHTRATIO
      Endif
      m.lnWIDTHRATIO = WIDTHRATIO
      m.lnHEIGHTRATIO = HEIGHTRATIO
    Endif

    *!* Grid
    If PEMSTATUS(m.toControl, 'HighlightRowLineWidth', 5)
      If m.llResizeGridHighlightRowLineWidth
        m.lnWIDTHRATIO = WIDTHRATIO
        m.lnHEIGHTRATIO = HEIGHTRATIO
      Else
        m.lnWIDTHRATIO = 1
        m.lnHEIGHTRATIO = 1
      Endif
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        m.toControl.HighlightRowLineWidth = Iif(Int(This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHighlightRowLineWidth')+1) * m.lnHEIGHTRATIO) < ;
          0, 0, Iif(Int(This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHighlightRowLineWidth')+1) * m.lnHEIGHTRATIO) > 7, ;
          7, Int(This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHighlightRowLineWidth')+1) * m.lnHEIGHTRATIO)))
      Else
        m.toControl.HighlightRowLineWidth = Iif(Int(m.toControl.nOriginalHighlightRowLineWidth * m.lnHEIGHTRATIO) < ;
          0, 0, Iif(Int(m.toControl.nOriginalHighlightRowLineWidth * m.lnHEIGHTRATIO) > 7, ;
          7, Int(m.toControl.nOriginalHighlightRowLineWidth * m.lnHEIGHTRATIO)))
      Endif
      m.lnWIDTHRATIO = WIDTHRATIO
      m.lnHEIGHTRATIO = HEIGHTRATIO
    Endif

    *!* Grid Dynamic fontsize
    If PEMSTATUS(m.toControl, 'DynamicFontSize', 5)
      If m.llResizeDynamicFontSize
        m.lnWIDTHRATIO = WIDTHRATIO
        m.lnHEIGHTRATIO = HEIGHTRATIO
      Else
        m.lnWIDTHRATIO = 1
        m.lnHEIGHTRATIO = 1
      Endif
      If m.lUseArray
        If !Empty(This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDynamicFontSize')+1))

          Local ;
            lcOldPoint

          m.lcOldPoint = Set('POINT')
          Set Point To '.'  && DynamicFontSize supports only . not ,

          m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

          *!* VAL() changed to EVAL()
          m.toControl.DynamicFontSize = Iif(Eval(This.aDimensions(Ascan(This.aDimensions, ;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDynamicFontSize')+1))* m.lnHEIGHTRATIO < ;
            This.nMinDynamicFontSize, Allt(Str(This.nMinDynamicFontSize)), ;
            ALLT(Str(Eval(This.aDimensions(Ascan(This.aDimensions, ;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDynamicFontSize')+1))* m.lnHEIGHTRATIO,5,1)))

          Set Point To (m.lcOldPoint)

        Endif
      Else

        Local ;
          lcOldPoint

        m.lcOldPoint = Set('POINT')
        Set Point To '.'  && DynamicFontSize supports only . not ,

        *!* VAL() changed to EVAL()
        If !Empty(m.toControl.nOriginalDynamicFontSize)
          m.toControl.DynamicFontSize = Iif(Eval(m.toControl.nOriginalDynamicFontSize) * m.lnHEIGHTRATIO < ;
            This.nMinDynamicFontSize, Allt(Str(This.nMinDynamicFontSize)),;
            ALLT(Str(Eval(m.toControl.nOriginalDynamicFontSize)* m.lnHEIGHTRATIO,5,1)))
        Endif

        Set Point To (m.lcOldPoint)

      Endif
      m.lnWIDTHRATIO = WIDTHRATIO
      m.lnHEIGHTRATIO = HEIGHTRATIO
    Endif

    *!* Editbox, listbox, ComboBox
    If PEMSTATUS(m.toControl, 'IntegralHeight', 5) And ;
        (!This.lVFP5 And !PEMSTATUS(m.toControl, 'IntegralHeight', 1) Or ;
        This.lVFP5 And Type('m.toControl.BaseClass') == 'C' And ;
        UPPER(m.toControl.BaseClass) # 'LISTBOX')

      *!* PEMSTATUS(m.toControl, 'IntegralHeight', 1) dosn't work in VFP5
      *!* NEITHER SYS(1269)

      *!* Editbox doesn't behave well if
      *!* IntegralHeight = .T. so change it to .F.

      If This.nReseting > 0
        m.toControl.IntegralHeight = .F.
      Else
        If m.lUseArray
          m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
          m.toControl.IntegralHeight = This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'lOriginalIntegralHeight')+1)
        Else
          m.toControl.IntegralHeight = m.toControl.lOriginalIntegralHeight
        Endif
      Endif
    Endif

    *!* ComboBox, EditBox, Spinner, TextBox
    *!* Not smaller than 0
    If PEMSTATUS(m.toControl, 'Margin', 5)
      If m.llResizeMargin
        m.lnWIDTHRATIO = WIDTHRATIO
        m.lnHEIGHTRATIO = HEIGHTRATIO
      Else
        m.lnWIDTHRATIO = 1
        m.lnHEIGHTRATIO = 1
      Endif
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        m.toControl.Margin = Max(0,This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalMargin')+1)* m.lnWIDTHRATIO)
      Else
        m.toControl.Margin = Max(0,m.toControl.nOriginalMargin* m.lnWIDTHRATIO)
      Endif
      m.lnWIDTHRATIO = WIDTHRATIO
      m.lnHEIGHTRATIO = HEIGHTRATIO
    Endif

    *!* Line
    *!* Allow Line Width resize. Default .F.
    If PEMSTATUS(m.toControl, 'BorderWidth', 5) And ;
        Type('m.toControl.BaseClass') == 'C' And ;
        UPPER(m.toControl.BaseClass) = 'LINE'

      If m.llResizeLineBorderWidth
        m.lnWIDTHRATIO = WIDTHRATIO
        m.lnHEIGHTRATIO = HEIGHTRATIO
      Else
        m.lnWIDTHRATIO = 1
        m.lnHEIGHTRATIO = 1
      Endif

      *!* 0 - 8192
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        m.toControl.BorderWidth = Iif(Int(This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalBorderWidth')+1) * m.lnHEIGHTRATIO) < ;
          0, 0, Iif(Int(This.aDimensions(Ascan(This.aDimensions, ;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalBorderWidth')+1) * m.lnHEIGHTRATIO) > 8192, ;
          8192, Int(This.aDimensions(Ascan(This.aDimensions, ;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalBorderWidth')+1) * m.lnHEIGHTRATIO)))
      Else
        m.toControl.BorderWidth = Iif(Int(m.toControl.nOriginalBorderWidth * m.lnHEIGHTRATIO) < ;
          0, 0, Iif(Int(m.toControl.nOriginalBorderWidth * m.lnHEIGHTRATIO) > 8192, ;
          8192, Int(m.toControl.nOriginalBorderWidth * m.lnHEIGHTRATIO)))
      Endif
      m.lnWIDTHRATIO = WIDTHRATIO
      m.lnHEIGHTRATIO = HEIGHTRATIO
    Endif

    *!* Shape
    *!* Allow Shape BorderWidth resize. Default .F.
    If PEMSTATUS(m.toControl, 'BorderWidth', 5) And ;
        Type('m.toControl.BaseClass') == 'C' And ;
        UPPER(m.toControl.BaseClass) = 'SHAPE'

      If m.llResizeShapeBorderWidth
        m.lnWIDTHRATIO = WIDTHRATIO
        m.lnHEIGHTRATIO = HEIGHTRATIO
      Else
        m.lnWIDTHRATIO = 1
        m.lnHEIGHTRATIO = 1
      Endif

      *!* 0 - 8192
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        m.toControl.BorderWidth = Iif(Int(This.aDimensions(Ascan(This.aDimensions, ;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalBorderWidth')+1) * m.lnHEIGHTRATIO) < ;
          0, 0, Iif(Int(This.aDimensions(Ascan(This.aDimensions, ;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalBorderWidth')+1) * m.lnHEIGHTRATIO) > 8192, ;
          8192, Int(This.aDimensions(Ascan(This.aDimensions, ;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalBorderWidth')+1) * m.lnHEIGHTRATIO)))
      Else
        m.toControl.BorderWidth = Iif(Int(m.toControl.nOriginalBorderWidth * m.lnHEIGHTRATIO) < ;
          0, 0, Iif(Int(m.toControl.nOriginalBorderWidth * m.lnHEIGHTRATIO) > 8192, ;
          8192, Int(m.toControl.nOriginalBorderWidth * m.lnHEIGHTRATIO)))
      Endif
      m.lnWIDTHRATIO = WIDTHRATIO
      m.lnHEIGHTRATIO = HEIGHTRATIO
    Endif

    *!* Circle, box, line etc. methods
    *!* Allow to resize DrawWidth (f.ex circle, line methods)
    *!* Not sure if this is ever used ?
    If PEMSTATUS(m.toControl, 'DrawWidth', 5)
      If m.llResizeDrawWidth
        m.lnWIDTHRATIO = WIDTHRATIO
        m.lnHEIGHTRATIO = HEIGHTRATIO
      Else
        m.lnWIDTHRATIO = 1
        m.lnHEIGHTRATIO = 1
      Endif
      *!* 1 - 32767
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        This.aDimensions(Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDrawWidth')+1)
        m.toControl.DrawWidth = Iif(Int(This.aDimensions(Ascan(This.aDimensions, ;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDrawWidth')+1) * m.lnHEIGHTRATIO) < ;
          1, 1, Iif(Int(This.aDimensions(Ascan(This.aDimensions, ;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDrawWidth')+1) * m.lnHEIGHTRATIO) > 32767, ;
          32767, Int(This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDrawWidth')+1) * m.lnHEIGHTRATIO)))
      Else
        m.toControl.DrawWidth = Iif(Int(m.toControl.nOriginalDrawWidth * m.lnHEIGHTRATIO) < ;
          1, 1, Iif(Int(m.toControl.nOriginalDrawWidth * m.lnHEIGHTRATIO) > 32767, ;
          32767, Int(m.toControl.nOriginalDrawWidth * m.lnHEIGHTRATIO)))
      Endif
      m.lnWIDTHRATIO = WIDTHRATIO
      m.lnHEIGHTRATIO = HEIGHTRATIO
    Endif

    *!* Some methods (circle, line, box, Pset)
    If PEMSTATUS(m.toControl, 'CurrentX', 5)
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        m.toControl.CurrentX = This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalCurrentX')+1)* m.lnWIDTHRATIO
      Else
        m.toControl.CurrentX = m.toControl.nOriginalCurrentX * m.lnWIDTHRATIO
      Endif
    Endif

    *!* Some methods (circle, line, box, Pset)
    If PEMSTATUS(m.toControl, 'CurrentY', 5)
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        m.toControl.CurrentY = This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalCurrentY')+1)* m.lnHEIGHTRATIO
      Else
        m.toControl.CurrentY = m.toControl.nOriginalCurrentY* m.lnHEIGHTRATIO
      Endif
    Endif

    *!* This is for a future use
    *!* ActiveX with SIZE ??
    If !Type('m.toControl.Size') == 'U' And !Isnull(m.toControl.Size)
      *!* PEMSTATUS(m.toControl, 'Size', 5)
      *!* Why Type() because Pemstatus can't read from ActiveX
      *!* and some application could use size as a method.
      *!* tnObjType is used when calling This.ResizeControls
      *!* If tnObjType = 1 resizing Font
      *!*
      If m.tnObjType = 1 && Or m.llResizeFontSize
        If m.llResizeFontSize
          m.lnWIDTHRATIO = WIDTHRATIO
          m.lnHEIGHTRATIO = HEIGHTRATIO
        Else
          m.lnWIDTHRATIO = 1
          m.lnHEIGHTRATIO = 1
        Endif
        If m.lUseArray
          m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
          m.toControl.Size = This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalSize')+1)* m.lnHEIGHTRATIO
        Else
          m.toControl.Size = m.toControl.nOriginalSize * m.lnHEIGHTRATIO
        Endif
        m.lnWIDTHRATIO = WIDTHRATIO
        m.lnHEIGHTRATIO = HEIGHTRATIO
      Endif
    Endif

    *!* This is for a future use
    If !Type('m.toControl.Radius') == 'U' And !Isnull(m.toControl.Radius) ;
        And This.lIsometric
      *!* PEMSTATUS(m.toControl, 'Radius', 5)
      *!* Type() used because some application could use Radius as a method.
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        m.toControl.Radius = This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalRadius')+1)* m.lnHEIGHTRATIO
      Else
        m.toControl.Radius = m.toControl.nOriginalRadius * m.lnHEIGHTRATIO
      Endif
    Endif

    *!* This is for a future use
    If !Type('m.toControl.Diameter') == 'U' And !Isnull(m.toControl.Diameter) ;
        And This.lIsometric
      *!* PEMSTATUS(m.toControl, 'Diameter', 5)
      *!* Type() used because some application could use Diameter as a method.
      If m.lUseArray
        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)
        m.toControl.Diameter = This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDiameter')+1)* m.lnHEIGHTRATIO
      Else
        m.toControl.Diameter = m.toControl.nOriginalDiameter * m.lnHEIGHTRATIO
      Endif
    Endif

  Endfunc

  Function SaveOriginalDimensions(toControl,tcObjName)
    *!* Save all Original dimensions

    *!* Sys(1272, m.toControl) with VFP3 and VFP5
    *!* returns CHR(0) right padded character string
    *!* Sys1272Fix function removes padded character

    Local loPage, loControl, lnCol, lUseArray

    *** If the object does not have an AddProperty method,
    *** we can't add the properties to save the original dimension.
    *** VFP5 hasn't AddProperty so we use This.aDimensions
    If !PEMSTATUS(m.toControl, 'AddProperty', 5) Or This.lVFP5
      m.lUseArray = .T.
    Endif

    If !Type('m.tcObjName') == 'C' Or !m.lUseArray
      m.tcObjName = ''
    Endif


    *!* Get Control specified Flags
    *!* All flags are saved to memory.
    *!* Actually only Sticky flags are needed to
    *!* save because they can also be read only.
    *!* Other flags are red every time when resizing
    *!* I.e. you can change flags to INDIVIDUAL control
    *!* at the run-time !!
    Local ;
      lcFlags, ;
      lcSys1272Fix

    m.lcFlags = This.GetFlags(m.toControl)

    If m.lUseArray

      m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

      If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'cOriginalFlags') > 0
        *!* Already exist so no cell added to the array
        This.aDimensions(Ascan(This.aDimensions,;
          m.lcSys1272Fix+m.tcObjName+'*'+'cOriginalFlags')+1) = m.lcFlags
      Else
        This.nADimX = This.nADimX + 1
        Dimension This.aDimensions(This.nADimX,2)
        This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'cOriginalFlags'
        This.aDimensions(This.nADimX,2) = m.lcFlags
      Endif

    Else
      m.toControl.AddProperty('cOriginalFlags', m.lcFlags)
    Endif
    *!* Saving object flags ends

    *!* Save control dimensions
    If PEMSTATUS(m.toControl, 'Width', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth')+1) = m.toControl.Width
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalWidth'
          This.aDimensions(This.nADimX,2) = m.toControl.Width
        Endif

      Else
        m.toControl.AddProperty('nOriginalWidth', m.toControl.Width)
      Endif
    Endif

    If PEMSTATUS(m.toControl, 'Height', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight')+1) = m.toControl.Height
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeight'
          This.aDimensions(This.nADimX,2) = m.toControl.Height
        Endif
      Else
        m.toControl.AddProperty('nOriginalHeight', m.toControl.Height)
      Endif
    Endif

    If PEMSTATUS(m.toControl, 'Top', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop')+1) = m.toControl.Top
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalTop'
          This.aDimensions(This.nADimX,2) = m.toControl.Top
        Endif
      Else
        m.toControl.AddProperty('nOriginalTop', m.toControl.Top)
      Endif
    Endif

    If PEMSTATUS(m.toControl, 'Left', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft')+1) = m.toControl.Left
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalLeft'
          This.aDimensions(This.nADimX,2) = m.toControl.Left
        Endif
      Else
        m.toControl.AddProperty('nOriginalLeft', m.toControl.Left)
      Endif
    Endif

    If PEMSTATUS(m.toControl, 'Fontsize', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalFontSize') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalFontSize')+1) = m.toControl.FontSize
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalFontSize'
          This.aDimensions(This.nADimX,2) = m.toControl.FontSize
        Endif
      Else
        m.toControl.AddProperty('nOriginalFontSize', m.toControl.FontSize)
      Endif
    Endif

    *!* Pageframe
    If PEMSTATUS(m.toControl, 'PageWidth', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalPageWidth') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalPageWidth')+1) = m.toControl.PageWidth
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalPageWidth'
          This.aDimensions(This.nADimX,2) = m.toControl.PageWidth
        Endif
      Else
        m.toControl.AddProperty('nOriginalPageWidth', m.toControl.PageWidth)
      Endif
    Endif

    *!* Pageframe
    If PEMSTATUS(m.toControl, 'PageHeight', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalPageHeight') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalPageHeight')+1) = m.toControl.PageHeight
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalPageHeight'
          This.aDimensions(This.nADimX,2) = m.toControl.PageHeight
        Endif
      Else
        m.toControl.AddProperty('nOriginalPageHeight', m.toControl.PageHeight)
      Endif
    Endif

    *!* Grid
    If PEMSTATUS(m.toControl, 'GridLineWidth', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalGridLineWidth') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalGridLineWidth')+1) = m.toControl.GridLineWidth
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalGridLineWidth'
          This.aDimensions(This.nADimX,2) = m.toControl.GridLineWidth
        Endif
      Else
        m.toControl.AddProperty('nOriginalGridLineWidth', m.toControl.GridLineWidth)
      Endif
    Endif

    *!* Grid
    If PEMSTATUS(m.toControl, 'RowHeight', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalRowHeight') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalRowHeight')+1) = m.toControl.RowHeight
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalRowHeight'
          This.aDimensions(This.nADimX,2) = m.toControl.RowHeight
        Endif
      Else
        m.toControl.AddProperty('nOriginalRowHeight', m.toControl.RowHeight)
      Endif
    Endif

    *!* Grid
    If PEMSTATUS(m.toControl, 'HeaderHeight', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeaderHeight') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeaderHeight')+1) = m.toControl.HeaderHeight
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHeaderHeight'
          This.aDimensions(This.nADimX,2) = m.toControl.HeaderHeight
        Endif
      Else
        m.toControl.AddProperty('nOriginalHeaderHeight', m.toControl.HeaderHeight)
      Endif
    Endif

    *!* Grid
    If PEMSTATUS(m.toControl, 'HighlightRowLineWidth', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHighlightRowLineWidth') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHighlightRowLineWidth')+1) = m.toControl.HighlightRowLineWidth
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalHighlightRowLineWidth'
          This.aDimensions(This.nADimX,2) = m.toControl.HighlightRowLineWidth
        Endif
      Else
        m.toControl.AddProperty('nOriginalHighlightRowLineWidth', m.toControl.HighlightRowLineWidth)
      Endif
    Endif

    *!* Column
    If PEMSTATUS(m.toControl, 'DynamicFontSize', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDynamicFontSize') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDynamicFontSize')+1) = Allt(m.toControl.DynamicFontSize)
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDynamicFontSize'
          This.aDimensions(This.nADimX,2) = Allt(m.toControl.DynamicFontSize)
        Endif
      Else
        m.toControl.AddProperty('nOriginalDynamicFontSize', Allt(m.toControl.DynamicFontSize))
      Endif
    Endif

    *!* Listbox and Combobox
    If PEMSTATUS(m.toControl, 'ColumnWidths', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalColumnWidths') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalColumnWidths')+1) = m.toControl.ColumnWidths
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalColumnWidths'
          This.aDimensions(This.nADimX,2) = m.toControl.ColumnWidths
        Endif
      Else
        m.toControl.AddProperty('nOriginalColumnWidths', m.toControl.ColumnWidths)
      Endif
    Endif

    *!* Editbox, Listbox, and Combobox
    If PEMSTATUS(m.toControl, 'IntegralHeight', 5) And ;
        !PEMSTATUS(m.toControl, 'IntegralHeight', 1)
      *!* Editbox doesn't behave well if
      *!* IntegralHeight = .T.
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'lOriginalIntegralHeight') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'lOriginalIntegralHeight')+1) = m.toControl.IntegralHeight
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'lOriginalIntegralHeight'
          This.aDimensions(This.nADimX,2) = m.toControl.IntegralHeight
        Endif
      Else
        m.toControl.AddProperty('lOriginalIntegralHeight', m.toControl.IntegralHeight)
      Endif
    Endif

    *!* ComboBox, EditBox, Spinner, TextBox
    If PEMSTATUS(m.toControl, 'Margin', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalMargin') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalMargin')+1) = m.toControl.Margin
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalMargin'
          This.aDimensions(This.nADimX,2) = m.toControl.Margin
        Endif
      Else
        m.toControl.AddProperty('nOriginalMargin', m.toControl.Margin)
      Endif
    Endif

    *!* Line, Shape
    If PEMSTATUS(m.toControl, 'BorderWidth', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalBorderWidth') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalBorderWidth')+1) = m.toControl.BorderWidth
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalBorderWidth'
          This.aDimensions(This.nADimX,2) = m.toControl.BorderWidth
        Endif
      Else
        m.toControl.AddProperty('nOriginalBorderWidth', m.toControl.BorderWidth)
      Endif
    Endif

    *!* Some methods (circle, line, box)
    If PEMSTATUS(m.toControl, 'DrawWidth', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDrawWidth') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDrawWidth')+1) = m.toControl.DrawWidth
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDrawWidth'
          This.aDimensions(This.nADimX,2) = m.toControl.DrawWidth
        Endif
      Else
        m.toControl.AddProperty('nOriginalDrawWidth', m.toControl.DrawWidth)
      Endif
    Endif

    *!* Some methods (circle, line, box, Pset)
    If PEMSTATUS(m.toControl, 'CurrentX', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalCurrentX') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalCurrentX')+1) = m.toControl.CurrentX
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalCurrentX'
          This.aDimensions(This.nADimX,2) = m.toControl.CurrentX
        Endif
      Else
        m.toControl.AddProperty('nOriginalCurrentX', m.toControl.CurrentX)
      Endif
    Endif

    *!* Some methods (circle, line, box, Pset)
    If PEMSTATUS(m.toControl, 'CurrentY', 5)
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalCurrentY') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalCurrentY')+1) = m.toControl.CurrentY
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalCurrentY'
          This.aDimensions(This.nADimX,2) = m.toControl.CurrentY
        Endif
      Else
        m.toControl.AddProperty('nOriginalCurrentY', m.toControl.CurrentY)
      Endif
    Endif

    *!* ActiveX or others with SIZE, Is there any??
    If !Type('m.toControl.Size') == 'U' And !Isnull(m.toControl.Size)
      *!* PEMSTATUS(m.toControl, 'Size', 5)
      *!* Why Type() because Pemstatus can't read from ActiveX
      *!* and some application could use size as a method.
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalSize') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalSize')+1) = m.toControl.Size
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalSize'
          This.aDimensions(This.nADimX,2) = m.toControl.Size
        Endif
      Else
        m.toControl.AddProperty('nOriginalSize', m.toControl.Size)
      Endif
    Endif

    *!* For a future use
    If !Type('m.toControl.Radius') == 'U' And !Isnull(m.toControl.Radius)
      *!* PEMSTATUS(m.toControl, 'Radius', 5)
      *!* Type() used because some application could use Radius as a method.
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalRadius') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalRadius')+1) = m.toControl.Radius
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalRadius'
          This.aDimensions(This.nADimX,2) = m.toControl.Radius
        Endif
      Else
        m.toControl.AddProperty('nOriginalRadius', m.toControl.Radius)
      Endif
    Endif

    *!* For a future use
    If !Type('m.toControl.Diameter') == 'U' And !Isnull(m.toControl.Diameter)
      *!* PEMSTATUS(m.toControl, 'Diameter', 5)
      *!* Type() used because some application could use Diameter as a method.
      If m.lUseArray

        m.lcSys1272Fix = This.Sys1272Fix(m.toControl)

        If Ascan(This.aDimensions,m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDiameter') > 0
          *!* Already exist so no cell added to the array
          This.aDimensions(Ascan(This.aDimensions,;
            m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDiameter')+1) = m.toControl.Diameter
        Else
          This.nADimX = This.nADimX + 1
          Dimension This.aDimensions(This.nADimX,2)
          This.aDimensions(This.nADimX,1) = m.lcSys1272Fix+m.tcObjName+'*'+'nOriginalDiameter'
          This.aDimensions(This.nADimX,2) = m.toControl.Diameter
        Endif
      Else
        m.toControl.AddProperty('nOriginalDiameter', m.toControl.Diameter)
      Endif
    Endif

    *!* Look beneath. Also take care of containers.
    Do Case
      Case Type('m.toControl.BaseClass') == 'C' And ;
          UPPER(m.toControl.BaseClass) = 'PAGEFRAME'

        For Each m.loPage In m.toControl.Pages
          This.SaveOriginalDimensions(loPage)
        Endfor

      Case Type('m.toControl.BaseClass') == 'C' And ;
          INLIST(Upper(m.toControl.BaseClass), 'PAGE', 'CONTAINER', 'COLUMN')

        For Each m.loControl In m.toControl.Controls
          This.SaveOriginalDimensions(loControl)
        Endfor

      Case Type('m.toControl.BaseClass') == 'C' And ;
          UPPER(m.toControl.BaseClass) = 'GRID'

        For lnCol = 1 To m.toControl.ColumnCount
          This.SaveOriginalDimensions(m.toControl.Columns(lnCol))
        Endfor

        * Case INLIST( UPPER( toControl.BaseClass ), 'COMBOBOX', 'LISTBOX' )

      Case Type('m.toControl.BaseClass') == 'C' And ;
          INLIST(Upper(Alltrim(m.toControl.BaseClass)), 'COMMANDGROUP', 'OPTIONGROUP')
        Local lnButton
        For lnButton = 1 To m.toControl.ButtonCount
          This.SaveOriginalDimensions(m.toControl.Buttons(lnButton))
        Endfor

      Case Type('m.toControl.BaseClass') == 'C' And ;
          UPPER(m.toControl.BaseClass) = 'OLECONTROL'
        *!* If tehere are any Control collections
        *!* Usually none
        If !Type('m.toControl.Controls') == 'U' And !Isnull(m.toControl.Controls)
          For Each m.loControl In m.toControl.Controls
            This.SaveOriginalDimensions(loControl)
          Endfor
        Endif

        *!* Object dimensions
        If Type('m.toControl.Object') == 'O' And !Isnull(m.toControl.Object)
          *!* MS OUTLINE, TreeView, ListView, FlexGrid, DBGrid
          *!* VFP3 and VFP5 cannot dig the object name from ActiveX with
          *!* Sys(1272, m.toControl) so wee need to pass the object name as a parameter
          If !Type('m.toControl.Object.Font.Size') == 'U' And !Isnull(m.toControl.Object.Font.Size)
            This.SaveOriginalDimensions(m.toControl.Object.Font,This.Sys1272Fix(m.toControl)+'.Object.Font')
          Endif

          *!* MS CALENDAR
          If !Type('m.toControl.Object.Dayfont.Size') == 'U' And !Isnull(m.toControl.Object.Dayfont.Size)
            This.SaveOriginalDimensions(m.toControl.Object.Dayfont,This.Sys1272Fix(m.toControl)+'.Object.Dayfont')
          Endif
          If !Type('m.toControl.Object.Gridfont.Size') == 'U' And !Isnull(m.toControl.Object.Gridfont.Size)
            This.SaveOriginalDimensions(m.toControl.Object.Gridfont,This.Sys1272Fix(m.toControl)+'.Object.Gridfont')
          Endif
          If !Type('m.toControl.Object.Titlefont.Size') == 'U' And !Isnull(m.toControl.Object.Titlefont.Size)
            This.SaveOriginalDimensions(m.toControl.Object.Titlefont,This.Sys1272Fix(m.toControl)+'.Object.Titlefont')
          Endif

          *!* Add other Activex's font sizes and other dimensions here
          *!* But please send me an e-mail what so added that I can upgrade this tool
          *!* to others.

        Endif

      Otherwise
        *!* This is for future and message purpose
        *!*
    Endcase

  Endfunc

  Protected Function GetFlags(toControl)

    Local ;
      lcTmpSeparatorProperty, ;
      lcSeparatorProperty, ;
      lnFlagsStart, ;
      lcFlags

    *!* Separator property for this control (m.toControl)
    m.lcTmpSeparatorProperty = This.cSeparatorProperty

    If Type('toControl.&lcTmpSeparatorProperty') == 'C'

      m.lcSeparatorProperty = ;
        toControl.&lcTmpSeparatorProperty

      * m.lcSeparatorProperty = &lcSeparatorProperty

      m.lnFlagsStart = Rat(This.cSeparator,m.lcSeparatorProperty)
    Else
      m.lnFlagsStart = 0
    Endif

    *!* Is flags found
    If m.lnFlagsStart > 0

      *!* Start point just after cSeparator
      m.lnFlagsStart = m.lnFlagsStart + Len(Alltr(This.cSeparator))

      *!* Stick Left
      m.lcFlags = ;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart, 1)), ;
        IIF(This.lStickLeft,'T','F'))

      *!* Stick Top
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+1, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+1, 1)), ;
        IIF(This.lStickTop,'T','F'))

      *!* Stic Right
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+2, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+2, 1)), ;
        IIF(This.lStickRight,'T','F'))

      *!* Stick Bottom
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+3, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+3, 1)), ;
        IIF(This.lStickBottom,'T','F'))

      *!* lResizeFontSize
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+4, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+4, 1)), ;
        IIF(This.lResizeFontSize,'T','F'))

      *!* nMinFontSize
      m.lcFlags = m.lcFlags +;
        PADL(Int(Min(Max(Val(Subs(m.lcSeparatorProperty, m.lnFlagsStart + 5, 2)), ;
        This.nMinFontSize),4)),2,'0')

      *!* lResizeMargin
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+7, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+7, 1)), ;
        IIF(This.lResizeMargin,'T','F'))

      *!* lResizeLineBorderWidth
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+8, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+8, 1)), ;
        IIF(This.lResizeLineBorderWidth,'T','F'))

      *!* lResizeShapeBorderWidth
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+9, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+9, 1)), ;
        IIF(This.lResizeShapeBorderWidth,'T','F'))

      *!* lResizeDrawWidth
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+10, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+10, 1)), ;
        IIF(This.lResizeDrawWidth,'T','F'))

      *!* lResizeGridLineWidth
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+11, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+11, 1)), ;
        IIF(This.lResizeGridLineWidth,'T','F'))

      *!* lResizeDynamicFontSize
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+12, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+12, 1)), ;
        IIF(This.lResizeDynamicFontSize,'T','F'))

      *!* nMinDynamicFontSize
      m.lcFlags = m.lcFlags +;
        PADL(Int(Min(Max(Val(Subs(m.lcSeparatorProperty, m.lnFlagsStart+13, 2)), ;
        This.nMinDynamicFontSize),4)),2,'0')

      *!* lResizeGridHeaderHeight
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+15, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+15, 1)), ;
        IIF(This.lResizeGridHeaderHeight,'T','F'))

      *!* lResizeGridColumnWidth
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+16, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+16, 1)), ;
        IIF(This.lResizeGridColumnWidth,'T','F'))

      *!* lResizeGridRowHeight
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+17, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+17, 1)), ;
        IIF(This.lResizeGridRowHeight,'T','F'))

      *!* lResizeGridHighlightRowLineWidth
      m.lcFlags = m.lcFlags +;
        IIF(Upper(Subs(m.lcSeparatorProperty, m.lnFlagsStart+18, 1)) $ 'TF', ;
        UPPER(Subs(m.lcSeparatorProperty, m.lnFlagsStart+18, 1)), ;
        IIF(This.lResizeGridHighlightRowLineWidth,'T','F'))

    Else

      m.lcFlags = Iif(This.lStickLeft,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lStickTop,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lStickRight,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lStickBottom,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeFontSize,'T','F')
      m.lcFlags = m.lcFlags + Padl(Int(This.nMinFontSize),2,'0')
      m.lcFlags = m.lcFlags + Iif(This.lResizeMargin,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeLineBorderWidth,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeShapeBorderWidth,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeDrawWidth,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeGridLineWidth,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeDynamicFontSize,'T','F')
      m.lcFlags = m.lcFlags + Padl(Int(This.nMinDynamicFontSize),2,'0')
      m.lcFlags = m.lcFlags + Iif(This.lResizeGridHeaderHeight,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeGridColumnWidth,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeGridRowHeight,'T','F')
      m.lcFlags = m.lcFlags + Iif(This.lResizeGridHighlightRowLineWidth,'T','F')
    Endif

    Return m.lcFlags

  Endfunc

  Function ShowResizeLogo(tlMode)

    If !Type('m.tlMode') == 'L'
      m.tlMode = .F.
    Endif

    Local ;
      cLogoName1, ;
      cLogoName2, ;
      lExit

    m.cLogoName1 = This.cResizeLogoName+'1'
    m.cLogoName2 = This.cResizeLogoName+'2'

    If !m.tlMode
      If Type('Thisform.&cLogoName1') = 'O' And !Isnull(Thisform.&cLogoName1)
        Thisform.&cLogoName1..Visible = .F.
        * Thisform.RemoveObject(m.cLogoName1)
      Endif
      If Type('Thisform.&cLogoName2') = 'O' And !Isnull(Thisform.&cLogoName2)
        Thisform.&cLogoName2..Visible = .F.
        * Thisform.RemoveObject(m.cLogoName2)
      Endif
      * This.cResizeLogoName = ''
      Return
    Else
      If !Empty(This.cResizeLogoName)
        If Type('Thisform.&cLogoName1') = 'O' And !Isnull(Thisform.&cLogoName1)
          Thisform.&cLogoName1..Visible = .T.
          * Thisform.RemoveObject(m.cLogoName1)
          m.lExit = .T.
        Endif
        If Type('Thisform.&cLogoName2') = 'O' And !Isnull(Thisform.&cLogoName2)
          Thisform.&cLogoName2..Visible = .T.
          * Thisform.RemoveObject(m.cLogoName2)
          m.lExit = .T.
        Endif
        If m.lExit
          Return
        Endif
      Endif
    Endif

    Local ;
      aFontTest[1], ;
      cLogoName0

    If !Afont(aFontTest,'Marlett')
      Messagebox('Marlett font missing, cannot add Resize logo.')
      Return .F.
    Endif

    m.cLogoName0 = 'lbl'+Substr(Sys(2015), 3)
    Do While !Type('Thisform.&cLogoName0') == 'U'
      m.cLogoName0 = 'lbl'+Substr(Sys(2015), 3)
    Enddo

    This.cResizeLogoName = m.cLogoName0
    m.cLogoName1 = m.cLogoName0+'1'
    m.cLogoName2 = m.cLogoName0+'2'

    Thisform.AddObject(m.cLogoName1,'ATResizerLogo')
    Thisform.AddObject(m.cLogoName2,'ATResizerLogo')
    Thisform.&cLogoName1..ZOrder(1)
    Thisform.&cLogoName2..ZOrder(1)
    Thisform.&cLogoName1..AutoSize = .T.
    Thisform.&cLogoName2..AutoSize = .T.
    Thisform.&cLogoName1..BackStyle = 0
    Thisform.&cLogoName2..BackStyle = 0
    Thisform.&cLogoName1..Caption = 'o'
    Thisform.&cLogoName2..Caption = 'p'
    Thisform.&cLogoName1..FontName = "Marlett"
    Thisform.&cLogoName2..FontName = "Marlett"
    Thisform.&cLogoName1..FontSize = 13
    Thisform.&cLogoName2..FontSize = 13
    Thisform.&cLogoName1..ForeColor = Rgb(254,254,254)
    Thisform.&cLogoName2..ForeColor = Rgb(127,127,127)
    Thisform.&cLogoName1..Left = (Thisform.Width - Fontmetric(7,'Marlett',12)-1)
    Thisform.&cLogoName2..Left = (Thisform.Width - Fontmetric(7,'Marlett',12)-1)
    Thisform.&cLogoName1..Top = (Thisform.Height - Fontmetric(1,'Marlett',12)-1)
    Thisform.&cLogoName2..Top = (Thisform.Height - Fontmetric(1,'Marlett',12)-1)
    Thisform.&cLogoName1..Visible = .T.
    Thisform.&cLogoName2..Visible = .T.

  Endfunc

  Protected Function Sys1272Fix(toControl)

    *!* VFP5 SYS(1272) bug with olecontrol
    *!* SYS(1272) Right padds multiple chr(0)
    *!* This function removes those caracters

    Local ;
      lcRetVal

    m.lcRetVal = Sys(1272, m.toControl)
    *!* 3/20/2001
    *!* Sys(1272) behaves very weirdly
    *!* VFP(5) pads also chr(26)
    *!* VFP(6) pads chr(0)
    *!* VFP(7) writes clsid_xxxx
    *!* so this version is universal to all versions
    *!* +15) means that you can have max. 9999 Olecontrol / container
    *!* add if needed :)
    * If AT(CHR(0),m.lcRetVal) > 0
    *   m.lcRetVal = Left(m.lcRetVal,at(CHR(0),m.lcRetVal)-1)
    If At('OLECONTROL',Upper(m.lcRetVal)) > 0
      m.lcRetVal = Left(m.lcRetVal,At('OLECONTROL',Upper(m.lcRetVal))+15)
      m.lcRetVal = Left(m.lcRetVal,Rat('.',m.lcRetVal))
    Endif
    Return m.lcRetVal
  Endfunc

Enddefine

Define Class ATResizerLogo As Label && Create Command button

  Procedure RightClick
    If _Screen.ActiveForm.Resizer.nShowResizeLogo = 2
      frmResizerLogo = Newobject("ATResizerRClick")
      frmResizerLogo.Show(1)
      frmResizerLogo = .Null.
      * READ EVENTS
    Endif
  Endproc

Enddefine

Define Class ATResizerRClick As Form
  Height = 281
  Width = 415
  DoCreate = .T.
  AutoCenter = .T.
  Caption = "ATResizer"
  WindowType = 1
  AlwaysOnTop = .T.
  Name = "ATResizerRClick"
  MaxButton = .F.
  MinButton = .F.
  oFrmCaption = ""
  oFrmResizer = .Null.

  Add Object Check1 As Checkbox With ;
    Top = 25, ;
    Left = 191, ;
    Height = 17, ;
    Width = 84, ;
    AutoSize = .T., ;
    TabIndex = 6, ;
    Visible = .F., ;
    ZOrderSet = 5, ;
    Name = "Check1"

  Add Object Check2 As Checkbox With ;
    Top = 89, ;
    Left = 191, ;
    Height = 17, ;
    Width = 86, ;
    AutoSize = .T., ;
    TabIndex = 9, ;
    Visible = .F., ;
    ZOrderSet = 6, ;
    Name = "Check2"

  Add Object Check3 As Checkbox With ;
    Top = 104, ;
    Left = 191, ;
    Height = 17, ;
    Width = 75, ;
    AutoSize = .T., ;
    TabIndex = 10, ;
    Visible = .F., ;
    ZOrderSet = 12, ;
    Name = "Check3"

  Add Object Check4 As Checkbox With ;
    Top = 119, ;
    Left = 191, ;
    Height = 17, ;
    Width = 84, ;
    AutoSize = .T., ;
    TabIndex = 11, ;
    Visible = .F., ;
    ZOrderSet = 4, ;
    Name = "Check4"

  Add Object Check5 As Checkbox With ;
    Top = 134, ;
    Left = 191, ;
    Height = 17, ;
    Width = 163, ;
    AutoSize = .T., ;
    TabIndex = 12, ;
    Visible = .F., ;
    ZOrderSet = 7, ;
    Name = "Check5"

  Add Object Check6 As Checkbox With ;
    Top = 149, ;
    Left = 191, ;
    Height = 17, ;
    Width = 113, ;
    AutoSize = .T., ;
    TabIndex = 13, ;
    Visible = .F., ;
    ZOrderSet = 9, ;
    Name = "Check6"

  Add Object Check7 As Checkbox With ;
    Top = 164, ;
    Left = 191, ;
    Height = 17, ;
    Width = 172, ;
    AutoSize = .T., ;
    TabIndex = 14, ;
    Visible = .F., ;
    ZOrderSet = 10, ;
    Name = "Check7"

  Add Object Check8 As Checkbox With ;
    Top = 179, ;
    Left = 191, ;
    Height = 17, ;
    Width = 209, ;
    AutoSize = .T., ;
    TabIndex = 15, ;
    Visible = .F., ;
    ZOrderSet = 8, ;
    Name = "Check8"

  Add Object Check9 As Checkbox With ;
    Top = 195, ;
    Left = 191, ;
    Height = 17, ;
    Width = 165, ;
    AutoSize = .T., ;
    TabIndex = 16, ;
    Visible = .F., ;
    ZOrderSet = 11, ;
    Name = "Check9"

  Add Object Check10 As Checkbox With ;
    Top = 210, ;
    Left = 191, ;
    Height = 17, ;
    Width = 164, ;
    AutoSize = .T., ;
    TabIndex = 17, ;
    Visible = .F., ;
    ZOrderSet = 16, ;
    Name = "Check10"

  Add Object Check11 As Checkbox With ;
    Top = 225, ;
    Left = 191, ;
    Height = 17, ;
    Width = 141, ;
    AutoSize = .T., ;
    TabIndex = 18, ;
    Visible = .F., ;
    ZOrderSet = 13, ;
    Name = "Check11"

  Add Object Check12 As Checkbox With ;
    Top = 240, ;
    Left = 191, ;
    Height = 17, ;
    Width = 212, ;
    AutoSize = .T., ;
    TabIndex = 19, ;
    Visible = .F., ;
    ZOrderSet = 14, ;
    Name = "Check12"

  Add Object Spinner1 As Spinner With ;
    Height = 22, ;
    KeyboardHighValue = 2, ;
    KeyboardLowValue = 0, ;
    Left = 191, ;
    SpinnerHighValue =   2.00, ;
    SpinnerLowValue =   0.00, ;
    TabIndex = 7, ;
    Top = 42, ;
    Visible = .F., ;
    Width = 45, ;
    ZOrderSet = 18, ;
    Name = "Spinner1"

  Add Object Spinner2 As Spinner With ;
    Height = 22, ;
    KeyboardHighValue = 2, ;
    KeyboardLowValue = 0, ;
    Left = 191, ;
    SpinnerHighValue =   2.00, ;
    SpinnerLowValue =   0.00, ;
    TabIndex = 8, ;
    Top = 66, ;
    Visible = .F., ;
    Width = 45, ;
    ZOrderSet = 20, ;
    Name = "Spinner2"

  Add Object Spinner3 As Spinner With ;
    Height = 22, ;
    KeyboardHighValue = 2, ;
    KeyboardLowValue = 0, ;
    Left = 191, ;
    SpinnerHighValue =   2.00, ;
    SpinnerLowValue =   0.00, ;
    TabIndex = 20, ;
    Top = 257, ;
    Visible = .F., ;
    Width = 45, ;
    ZOrderSet = 20, ;
    Name = "Spinner3"

  Add Object Spinner4 As Spinner With ;
    Height = 22, ;
    KeyboardHighValue = 3, ;
    KeyboardLowValue = 1, ;
    Left = 2, ;
    SpinnerHighValue =   3.00, ;
    SpinnerLowValue =   1.00, ;
    TabIndex = 1, ;
    Top = 27, ;
    Width = 53, ;
    ZOrderSet = 22, ;
    Value = 1, ;
    Name = "Spinner4"

  Add Object Spinner5 As Spinner With ;
    Height = 22, ;
    InputMask = "999", ;
    KeyboardHighValue = 250, ;
    KeyboardLowValue = 10, ;
    Left = 2, ;
    SpinnerHighValue = 250.00, ;
    SpinnerLowValue =  10.00, ;
    TabIndex = 2, ;
    Top = 52, ;
    Width = 53, ;
    ZOrderSet = 24, ;
    Value = 100, ;
    Name = "Spinner5"

  Add Object Spinner6 As Spinner With ;
    Height = 22, ;
    InputMask = "999", ;
    KeyboardHighValue = 250, ;
    KeyboardLowValue = 10, ;
    Left = 2, ;
    SpinnerHighValue = 250.00, ;
    SpinnerLowValue =  10.00, ;
    TabIndex = 3, ;
    Top = 77, ;
    Width = 53, ;
    ZOrderSet = 25, ;
    Value = 100, ;
    Name = "Spinner6"

  Add Object Command1 As CommandButton With ;
    Top = 253, ;
    Left = 4, ;
    Height = 26, ;
    Width = 167, ;
    TabIndex = 5, ;
    ZOrderSet = 15, ;
    Name = "Command1"

  Add Object Command2 As CommandButton With ;
    Top = 109, ;
    Left = 3, ;
    Height = 26, ;
    Width = 167, ;
    TabIndex = 4, ;
    ZOrderSet = 28, ;
    Name = "Command2"

  Add Object Label1 As Label With ;
    AutoSize = .T., ;
    Caption = "", ;
    Height = 17, ;
    Left = 242, ;
    Top = 45, ;
    Visible = .F., ;
    Width = 2, ;
    TabIndex = 22, ;
    ZOrderSet = 19, ;
    Name = "Label1"

  Add Object Label2 As Label With ;
    AutoSize = .T., ;
    Caption = "", ;
    Height = 17, ;
    Left = 242, ;
    Top = 69, ;
    Visible = .F., ;
    Width = 2, ;
    TabIndex = 23, ;
    ZOrderSet = 21, ;
    Name = "Label2"

  Add Object Label3 As Label With ;
    AutoSize = .T., ;
    Caption = "", ;
    Height = 17, ;
    Left = 242, ;
    Top = 260, ;
    Visible = .F., ;
    Width = 2, ;
    TabIndex = 24, ;
    ZOrderSet = 21, ;
    Name = "Label3"

  Add Object Label4 As Label With ;
    AutoSize = .T., ;
    Caption = "", ;
    Height = 17, ;
    Left = 60, ;
    Top = 31, ;
    Width = 2, ;
    TabIndex = 25, ;
    ZOrderSet = 23, ;
    Name = "Label4"

  Add Object Label5 As Label With ;
    AutoSize = .T., ;
    Height = 17, ;
    Left = 60, ;
    Top = 55, ;
    Width = 61, ;
    TabIndex = 26, ;
    ZOrderSet = 26, ;
    Name = "Label5"

  Add Object Label6 As Label With ;
    AutoSize = .T., ;
    Height = 17, ;
    Left = 60, ;
    Top = 80, ;
    Width = 69, ;
    TabIndex = 27, ;
    ZOrderSet = 27, ;
    Name = "Label6"

  Add Object Label7 As Label With ;
    AutoSize = .F., ;
    FontBold = .T., ;
    FontSize = 10, ;
    Height = 18, ;
    Left = 2, ;
    Top = 1, ;
    Width = 411, ;
    TabIndex = 21, ;
    ZOrderSet = 3, ;
    Name = "Label7"

  Procedure Init

    *!* Switch large RightClick window ON / OFF

    With This

      .oFrmCaption = _Screen.ActiveForm.Caption
      .oFrmResizer = _Screen.ActiveForm.Resizer

      .Check1.ControlSource = "This.Parent.oFrmResizer.lIsometric"
      .Check2.ControlSource = "This.Parent.oFrmResizer.lResizeFontSize"
      .Check3.ControlSource = "This.Parent.oFrmResizer.lResizeMargin"
      .Check4.ControlSource = "This.Parent.oFrmResizer.lResizeLineBorderWidth"
      .Check5.ControlSource = "This.Parent.oFrmResizer.lResizeShapeBorderWidth"
      .Check6.ControlSource = "This.Parent.oFrmResizer.lResizeDrawWidth"
      .Check7.ControlSource = "This.Parent.oFrmResizer.lResizeGridLineWidth"
      .Check8.ControlSource = "This.Parent.oFrmResizer.lResizeDynamicFontSize"
      .Check9.ControlSource = "This.Parent.oFrmResizer.lResizeGridHeaderHeight"
      .Check10.ControlSource = "This.Parent.oFrmResizer.lResizeGridColumnWidth"
      .Check11.ControlSource = "This.Parent.oFrmResizer.lResizeGridRowHeight"
      .Check12.ControlSource = "This.Parent.oFrmResizer.lResizeGridHighlightRowLineWidth"

      .Spinner1.ControlSource = "This.Parent.oFrmResizer.nShowInfo"
      .Spinner2.ControlSource = "This.Parent.oFrmResizer.nStickyMode"
      .Spinner3.ControlSource = "This.Parent.oFrmResizer.nShowResizeLogo"
      .Spinner4.ControlSource = "This.Parent.oFrmResizer.nPerCentageMode"

      *!* VFP 3 and 5
      If !'ATTOOLS' $ Upper(Set('PROCEDURE'))
        Set Procedure To ATTOOLS Additive
      Endif
      * .Addobject('Resizer','ATResizer')
      .AddObject('Resizer','ATResizer',.T.,0)
      * VFP 6 and better
      * .NewObject('Resizer','ATResizer','attools','Application',lParam1, nParam2, cParam3, cParam4)
      * .NewObject('Resizer','ATResizer','attools.prg',,.T.,0)

      .Resizer.nShowResizeLogo = 1
      * .Resizer.nShowInfo = 0
      * .Resizer.nStickyMode = 0

      .ScreenCaptions()
    Endwith
  Endproc

  * PROCEDURE Release
  *   DODEFAULT()
  * ENDPROC

  Procedure ParentRefresh
    Lparameters tnParam1
    *!* Refresh Checkboxes to the "parent" form
    With This.oFrmResizer
      If PCOUNT() = 1
        .Resize(m.tnParam1)
      Else
        .Resize()
      Endif
    Endwith
  Endproc

  Procedure Resize
    With This
      .Resizer.Resize()
    Endwith
  Endproc

  Protected Procedure ScreenCaptions

    With This

      .Check1.Visible = .T.
      .Check2.Visible = .T.
      .Check3.Visible = .T.
      .Check4.Visible = .T.
      .Check5.Visible = .T.
      .Check6.Visible = .T.
      .Check7.Visible = .T.
      .Check8.Visible = .T.
      .Check9.Visible = .T.
      .Check10.Visible = .T.
      .Check11.Visible = .T.
      .Check12.Visible = .T.

      .Spinner1.Visible = .T.
      .Spinner2.Visible = .T.
      .Spinner3.Visible = .T.

      .Label1.Visible = .T.
      .Label2.Visible = .T.
      .Label3.Visible = .T.

      *!* Finnish
      *!* .Check1.Caption = "Isomterinen"
      *!* .Check2.Caption = "Kirjasinkoko"
      *!* .Check3.Caption = "Marginaali"
      *!* .Check4.Caption = "Viivanleveys"
      *!* .Check5.Caption = "Viivanleveys (suorakaiteet)"
      *!* .Check6.Caption = "Piirtoviivan leveys"
      *!* .Check7.Caption = "Taulukkon pystyviivan leveys"
      *!* .Check8.Caption = "Taulukon dynaaminen kirjasinkoko"
      *!* .Check9.Caption = "Taulukon otsikkon korkeus"
      *!* .Check10.Caption = "Taulukon sarakkeenleveys"
      *!* .Check11.Caption = "Taulukon rivin korkeus"
      *!* .Check12.Caption = "Taulukon valitun rivin viivan korkeus"
      *!*
      *!* .Command1.Caption = "Palauta alkuper‰inen koko"
      *!* .Command2.Caption = "Muuta koko %-korkeus/leveys"
      *!*
      *!* .Label5.Caption = "% - Leveys"
      *!* .Label6.Caption = "% - Korkeus"
      *!* .Label7.Caption = .oFrmCaption + " koko"
      *!*
      *!* Do case
      *!*   Case .Spinner1.Value = 2
      *!*     .Label1.Caption = "N‰yt‰ Info (laatikko)"
      *!*   Case .Spinner1.Value = 2
      *!*     .Label1.Caption = "N‰yt‰ info (Ikkuna)"
      *!*   Otherwise
      *!*     .Label1.Caption = "ƒl‰ n‰yt‰ infoa"
      *!* Endcase
      *!*
      *!* Do case
      *!*   Case .Spinner2.Value = 2
      *!*     .Label2.Caption = "Tahmea p‰‰ll‰ (Ajonaikainen)"
      *!*   Case .Spinner2.Value = 1
      *!*     .Label2.Caption = "Tahmea p‰‰ll‰"
      *!*   Otherwise
      *!*     .Label2.Caption = "Tahmea pois"
      *!* Endcase
      *!*
      *!* Do case
      *!*   Case .Spinner3.Value = 2
      *!*     .Label3.Caption = "Logo (Oikea klik p‰‰ll‰)"
      *!*  CASE .Spinner3.Value = 1
      *!*     .Label3.Caption = "Logo (Oikea klik pois)"
      *!*   Otherwise
      *!*     .Label3.Caption = "Ei logoa"
      *!* Endcase
      *!*
      *!* Do case
      *!*   Case .Spinner4.Value = 3
      *!*     .Label4.Caption = "% nykyisest‰"
      *!*   Case .Spinner4.Value = 2
      *!*     .Label4.Caption = "% talletetusta"
      *!*   Otherwise
      *!*     .Label4.Caption = "% alkuper‰isest‰"
      *!* Endcase

      *!* English
      .Check1.Caption = "Isomtric"
      .Check2.Caption = "Fontsize"
      .Check3.Caption = "Margin"
      .Check4.Caption = "Line border width"
      .Check5.Caption = "Shape border width"
      .Check6.Caption = "Draw width"
      .Check7.Caption = "Grid line width"
      .Check8.Caption = "Dynamic font size"
      .Check9.Caption = "Grid header hegiht"
      .Check10.Caption = "Grid column width"
      .Check11.Caption = "Grid row height"
      .Check12.Caption = "Grid highlighted row line width"

      .Command1.Caption = "Restore original"
      .Command2.Caption = "%- Height/Width"

      .Label5.Caption = "% - Width"
      .Label6.Caption = "% - Height"
      .Label7.Caption = .oFrmCaption + " size"

      Do Case
        Case .Spinner1.Value = 2
          .Label1.Caption = "Show info (box)"
        Case .Spinner1.Value = 1
          .Label1.Caption = "Show info (window)"
        Otherwise
          .Label1.Caption = "No info"
      Endcase

      Do Case
        Case .Spinner2.Value = 2
          .Label2.Caption = "Sticky on (runtime)"
        Case .Spinner2.Value = 1
          .Label2.Caption = "Sticky on"
        Otherwise
          .Label2.Caption = "Sticky off"
      Endcase

      Do Case
        Case .Spinner3.Value = 2
          .Label3.Caption = "Show logo (Right click on)"
        Case .Spinner3.Value = 1
          .Label3.Caption = "Show logo (Right click off)"
        Otherwise
          .Label3.Caption = "No logo"
      Endcase

      Do Case
        Case .Spinner4.Value = 3
          .Label4.Caption = "% from current"
        Case .Spinner4.Value = 2
          .Label4.Caption = "% from saved"
        Otherwise
          .Label4.Caption = "% from original"
      Endcase

    Endwith

  Endproc

  Procedure Check12.Init
    This.Enabled = Iif(Val(Alltrim(Strtran(Upper(Version()),'VISUAL FOXPRO',''))) > 6,.T.,.F.)
  Endproc

  Procedure Check1.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Check2.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Check3.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Check4.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Check5.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Check6.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Check7.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Check8.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Check9.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Check10.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Check11.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Check12.Valid
    This.Parent.ParentRefresh()
  Endproc

  Procedure Command1.Click
    With This.Parent.oFrmResizer
      .ResetToDefault()
    Endwith
  Endproc

  Procedure Command2.Click
    With This.Parent.oFrmResizer
      .Resize(This.Parent.Spinner5.Value,This.Parent.Spinner5.Value)
    Endwith
  Endproc

  * PROCEDURE Check2.Valid
  *   dodefault()
  *   This.Parent.oFrmResizer.Resize()
  * ENDPROC

  Procedure Spinner1.InteractiveChange
    With This.Parent.oFrmResizer
      .nShowInfo = This.Value
    Endwith
    *!* Finnish
    *!* Do case
    *!*   Case This.Value = 2
    *!*     This.Parent.Label1.Caption = "N‰yt‰ Info (laatikko)"
    *!*   Case This.Value = 1
    *!*     This.Parent.Label1.Caption = "N‰yt‰ info (Ikkuna)"
    *!*   Otherwise
    *!*     This.Parent.Label1.Caption = "ƒl‰ n‰yt‰ infoa"
    *!* ENDCASE
    *!* English
    Do Case
      Case This.Value = 2
        This.Parent.Label1.Caption = "Show info (box)"
      Case This.Value = 1
        This.Parent.Label1.Caption = "Show info (window)"
      Otherwise
        This.Parent.Label1.Caption = "No info"
    Endcase
  Endproc

  Procedure Spinner2.InteractiveChange
    With This.Parent.oFrmResizer
      .nStickyMode = This.Value
    Endwith
    *!* Finnish
    *!* Do case
    *!*   Case This.Value = 2
    *!*     This.Parent.Label2.Caption = "Tahmea p‰‰ll‰ (Ajonaikainen)"
    *!*   Case This.Value = 1
    *!*     This.Parent.Label2.Caption = "Tahmea p‰‰ll‰"
    *!*   Otherwise
    *!*     This.Parent.Label2.Caption = "Tahmea pois"
    *!* Endcase
    *!* English
    Do Case
      Case This.Value = 2
        This.Parent.Label2.Caption = "Sticky on (runtime)"
      Case This.Value = 1
        This.Parent.Label2.Caption = "Sticky on"
      Otherwise
        This.Parent.Label2.Caption = "Sticky off"
    Endcase
  Endproc

  Procedure Spinner3.InteractiveChange
    With This.Parent.oFrmResizer
      .nShowResizeLogo = This.Value
      If This.Value = 0
        .ShowResizeLogo(.F.)
      Else
        .ShowResizeLogo(.T.)
      Endif
    Endwith
    *!* Finnish
    *!* Do case
    *!*   Case This.Value = 2
    *!*     This.Parent.Label3.Caption = "Logo (Oikea klik p‰‰ll‰)"
    *!*  CASE This.Value = 1
    *!*      This.Parent.Label3.Caption = "Logo (Oikea klik pois)"
    *!*   Otherwise
    *!*     This.Parent.Label3.Caption = "Ei logoa"
    *!* Endcase
    *!* English

    Do Case
      Case This.Value = 2
        This.Parent.Label3.Caption = "Show logo (Right click on)"
      Case This.Value = 1
        This.Parent.Label3.Caption = "Show logo (Right click off)"
      Otherwise
        This.Parent.Label3.Caption = "No logo"
    Endcase
  Endproc


  Procedure Spinner4.InteractiveChange
    With This.Parent.oFrmResizer
      .nPerCentageMode = This.Value
    Endwith
    *!* Finnish
    *!* Do case
    *!*   Case This.Value = 3
    *!*     This.Parent.Label4.Caption = "% nykyisest‰"
    *!*   Case This.Value = 2
    *!*     This.Parent.Label4.Caption = "% talletetusta"
    *!*   Otherwise
    *!*     This.Parent.Label4.Caption = "% alkuper‰isest‰"
    *!* Endcase
    *!* English
    Do Case
      Case This.Value = 3
        This.Parent.Label4.Caption = "% from current"
      Case This.Value = 2
        This.Parent.Label4.Caption = "% from saved"
      Otherwise
        This.Parent.Label4.Caption = "% from original"
    Endcase
  Endproc

  Procedure Spinner5.InteractiveChange
    DoDefault()
    If This.Parent.oFrmResizer.lIsometric
      This.Parent.Spinner6.Value = This.Value
    Endif
  Endproc

  Procedure Spinner6.InteractiveChange
    DoDefault()
    If This.Parent.oFrmResizer.lIsometric
      This.Parent.Spinner5.Value = This.Value
    Endif
  Endproc
Enddefine
